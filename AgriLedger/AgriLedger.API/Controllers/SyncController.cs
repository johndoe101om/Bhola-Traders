using AgriLedger.API.Data;
using AgriLedger.API.DTOs;
using AgriLedger.API.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text.Json;

namespace AgriLedger.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Produces("application/json")]
public class SyncController : ControllerBase
{
    private readonly AppDbContext _db;
    private readonly ILogger<SyncController> _logger;

    public SyncController(AppDbContext db, ILogger<SyncController> logger)
    {
        _db = db;
        _logger = logger;
    }

    // ── POST /api/v1/sync/push ────────────────────────────────────────
    /// <summary>
    /// Mobile app pushes queued offline changes.
    /// Server applies them and returns accepted/conflict IDs.
    /// </summary>
    [HttpPost("push")]
    public async Task<ActionResult<ApiResponse<SyncPushResponse>>> Push([FromBody] SyncPushRequest req)
    {
        var accepted = new List<string>();
        var conflicts = new List<SyncConflict>();

        foreach (var change in req.Changes)
        {
            try
            {
                await ApplyChange(change);
                accepted.Add(change.EntityId);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Sync conflict for entity {EntityId}", change.EntityId);
                conflicts.Add(new SyncConflict
                {
                    EntityId = change.EntityId,
                    Reason = ex.Message
                });

                // Log to sync queue for audit
                _db.SyncQueue.Add(new SyncQueueItem
                {
                    EntityType = change.EntityType,
                    EntityId = change.EntityId,
                    Operation = change.Operation,
                    Payload = JsonSerializer.Serialize(change.Payload),
                    LastError = ex.Message,
                    CreatedAt = DateTime.UtcNow
                });
            }
        }

        await _db.SaveChangesAsync();

        return Ok(ApiResponse<SyncPushResponse>.Ok(new SyncPushResponse
        {
            Accepted = accepted,
            Conflicts = conflicts,
            ServerTime = DateTime.UtcNow
        }));
    }

    // ── POST /api/v1/sync/pull ────────────────────────────────────────
    /// <summary>
    /// Mobile app pulls server changes since last sync timestamp.
    /// Used for multi-device sync.
    /// </summary>
    [HttpGet("pull")]
    public async Task<ActionResult<ApiResponse<object>>> Pull(
        [FromQuery] DateTime? since)
    {
        var cutoff = since ?? DateTime.UtcNow.AddDays(-7);

        var parties = await _db.Parties
            .AsNoTracking()
            .Where(p => p.UpdatedAt > cutoff)
            .ToListAsync();

        var transactions = await _db.Transactions
            .AsNoTracking()
            .Where(t => t.UpdatedAt > cutoff)
            .ToListAsync();

        var bags = await _db.BagMovements
            .AsNoTracking()
            .Where(b => b.UpdatedAt > cutoff)
            .ToListAsync();

        var employees = await _db.Employees
            .AsNoTracking()
            .Where(e => e.UpdatedAt > cutoff)
            .ToListAsync();

        var attendances = await _db.Attendances
            .AsNoTracking()
            .Where(a => a.UpdatedAt > cutoff)
            .ToListAsync();

        var employeePayments = await _db.EmployeePayments
            .AsNoTracking()
            .Where(ep => ep.UpdatedAt > cutoff)
            .ToListAsync();

        return Ok(ApiResponse<object>.Ok(new
        {
            server_time = DateTime.UtcNow,
            changes = new
            {
                parties,
                transactions,
                bag_movements = bags,
                employees,
                attendances,
                employee_payments = employeePayments
            },
            counts = new
            {
                parties = parties.Count,
                transactions = transactions.Count,
                bag_movements = bags.Count,
                employees = employees.Count,
                attendances = attendances.Count,
                employee_payments = employeePayments.Count
            }
        }));
    }

    // ── HELPERS ───────────────────────────────────────────────────────

    private async Task ApplyChange(SyncChangeItem change)
    {
        var payload = JsonSerializer.Serialize(change.Payload);
        var opts = new JsonSerializerOptions { PropertyNameCaseInsensitive = true };

        switch (change.EntityType.ToLower())
        {
            case "party":
                var party = JsonSerializer.Deserialize<Party>(payload, opts)
                    ?? throw new Exception("Invalid party payload");
                await UpsertParty(party);
                break;

            case "transaction":
                var txn = JsonSerializer.Deserialize<Transaction>(payload, opts)
                    ?? throw new Exception("Invalid transaction payload");
                await UpsertTransaction(txn);
                break;

            case "bag_movement":
                var bag = JsonSerializer.Deserialize<BagMovement>(payload, opts)
                    ?? throw new Exception("Invalid bag_movement payload");
                await UpsertBagMovement(bag);
                break;

            case "employee":
                var emp = JsonSerializer.Deserialize<Employee>(payload, opts)
                    ?? throw new Exception("Invalid employee payload");
                await UpsertEmployee(emp, change.Operation);
                break;

            case "attendance":
                var att = JsonSerializer.Deserialize<Attendance>(payload, opts)
                    ?? throw new Exception("Invalid attendance payload");
                await UpsertOrDeleteAttendance(att, change.Operation);
                break;

            case "employee_payment":
                var empPay = JsonSerializer.Deserialize<EmployeePayment>(payload, opts)
                    ?? throw new Exception("Invalid employee_payment payload");
                await UpsertOrDeleteEmployeePayment(empPay, change.Operation);
                break;

            default:
                throw new Exception($"Unknown entity type: {change.EntityType}");
        }
    }

    private async Task UpsertParty(Party incoming)
    {
        var existing = await _db.Parties.FindAsync(incoming.Id);
        if (existing == null)
        {
            _db.Parties.Add(incoming);
        }
        else
        {
            // Last-write-wins by UpdatedAt
            if (incoming.UpdatedAt > existing.UpdatedAt)
            {
                existing.Name = incoming.Name;
                existing.PartyType = incoming.PartyType;
                existing.Phone = incoming.Phone;
                existing.Village = incoming.Village;
                existing.Notes = incoming.Notes;
                existing.IsActive = incoming.IsActive;
                existing.UpdatedAt = incoming.UpdatedAt;
                existing.SyncedAt = DateTime.UtcNow;
            }
        }
    }

    private async Task UpsertTransaction(Transaction incoming)
    {
        var existing = await _db.Transactions.FindAsync(incoming.Id);
        if (existing == null)
        {
            incoming.SyncedAt = DateTime.UtcNow;
            _db.Transactions.Add(incoming);
        }
        else
        {
            if (incoming.UpdatedAt > existing.UpdatedAt)
            {
                existing.Commodity = incoming.Commodity;
                existing.QuantityKg = incoming.QuantityKg;
                existing.RatePerKg = incoming.RatePerKg;
                existing.Amount = incoming.Amount;
                existing.Notes = incoming.Notes;
                existing.IsDeleted = incoming.IsDeleted;
                existing.UpdatedAt = incoming.UpdatedAt;
                existing.SyncedAt = DateTime.UtcNow;
            }
        }
    }

    private async Task UpsertBagMovement(BagMovement incoming)
    {
        var existing = await _db.BagMovements.FindAsync(incoming.Id);
        if (existing == null)
        {
            incoming.SyncedAt = DateTime.UtcNow;
            _db.BagMovements.Add(incoming);
        }
        else
        {
            if (incoming.UpdatedAt > existing.UpdatedAt)
            {
                existing.Quantity = incoming.Quantity;
                existing.Notes = incoming.Notes;
                existing.UpdatedAt = incoming.UpdatedAt;
                existing.SyncedAt = DateTime.UtcNow;
            }
        }
    }

    private async Task UpsertEmployee(Employee incoming, string operation)
    {
        var existing = await _db.Employees.FindAsync(incoming.Id);
        if (existing == null)
        {
            if (operation == "delete")
            {
                incoming.IsActive = false;
                incoming.IsDeleted = true;
            }
            incoming.SyncedAt = DateTime.UtcNow;
            _db.Employees.Add(incoming);
            return;
        }

        if (operation == "delete")
        {
            existing.IsActive = false;
            existing.IsDeleted = true;
            existing.UpdatedAt = DateTime.UtcNow;
            existing.SyncedAt = DateTime.UtcNow;
            return;
        }

        if (incoming.UpdatedAt > existing.UpdatedAt)
        {
            existing.Name = incoming.Name;
            existing.Phone = incoming.Phone;
            existing.Email = incoming.Email;
            existing.DailyWageRate = incoming.DailyWageRate;
            existing.AadhaarNumber = incoming.AadhaarNumber;
            existing.Address = incoming.Address;
            existing.JoiningDate = incoming.JoiningDate;
            existing.EmployeeType = incoming.EmployeeType;
            existing.TeamGroup = incoming.TeamGroup;
            existing.IsActive = incoming.IsActive;
            existing.LeftDate = incoming.LeftDate;
            existing.LeaveReason = incoming.LeaveReason;
            existing.IsDeleted = incoming.IsDeleted;
            existing.EmergencyContact = incoming.EmergencyContact;
            existing.Notes = incoming.Notes;
            existing.UpdatedAt = incoming.UpdatedAt;
            existing.SyncedAt = DateTime.UtcNow;
        }
    }

    private async Task UpsertOrDeleteAttendance(Attendance incoming, string operation)
    {
        var existing = await _db.Attendances.FindAsync(incoming.Id)
            ?? await _db.Attendances.FirstOrDefaultAsync(a =>
                a.EmployeeId == incoming.EmployeeId && a.AttendanceDate == incoming.AttendanceDate);

        if (operation == "delete")
        {
            if (existing != null) _db.Attendances.Remove(existing);
            return;
        }

        if (existing == null)
        {
            incoming.SyncedAt = DateTime.UtcNow;
            _db.Attendances.Add(incoming);
        }
        else if (incoming.UpdatedAt > existing.UpdatedAt)
        {
            existing.Status = incoming.Status;
            existing.AbsenceReason = incoming.AbsenceReason;
            existing.VoiceRaw = incoming.VoiceRaw;
            existing.OvertimeHours = incoming.OvertimeHours;
            existing.Notes = incoming.Notes;
            existing.UpdatedAt = incoming.UpdatedAt;
            existing.SyncedAt = DateTime.UtcNow;
        }
    }

    private async Task UpsertOrDeleteEmployeePayment(EmployeePayment incoming, string operation)
    {
        var existing = await _db.EmployeePayments.FindAsync(incoming.Id);
        if (operation == "delete")
        {
            if (existing != null) _db.EmployeePayments.Remove(existing);
            return;
        }

        if (existing == null)
        {
            incoming.SyncedAt = DateTime.UtcNow;
            _db.EmployeePayments.Add(incoming);
        }
        else if (incoming.UpdatedAt > existing.UpdatedAt)
        {
            existing.PaymentDate = incoming.PaymentDate;
            existing.Amount = incoming.Amount;
            existing.PaymentMode = incoming.PaymentMode;
            existing.PaymentType = incoming.PaymentType;
            existing.ReferenceNumber = incoming.ReferenceNumber;
            existing.Notes = incoming.Notes;
            existing.VoiceRaw = incoming.VoiceRaw;
            existing.UpdatedAt = incoming.UpdatedAt;
            existing.SyncedAt = DateTime.UtcNow;
        }
    }
}
