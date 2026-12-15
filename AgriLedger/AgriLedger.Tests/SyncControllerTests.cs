using System.Text.Json;
using AgriLedger.API.Controllers;
using AgriLedger.API.Data;
using AgriLedger.API.DTOs;
using AgriLedger.API.Models;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Logging.Abstractions;
using Xunit;

namespace AgriLedger.Tests;

public class SyncControllerTests : IDisposable
{
    private readonly AppDbContext _context;
    private readonly SqliteConnection _connection;
    private readonly SyncController _controller;

    public SyncControllerTests()
    {
        (_context, _connection) = TestDbContextFactory.CreateInMemoryDbContext();
        _controller = new SyncController(_context, NullLogger<SyncController>.Instance);
    }

    public void Dispose()
    {
        _context.Dispose();
        _connection.Dispose();
    }

    [Fact]
    public async Task Push_EmployeeWithExitFieldsAttendanceAndPayment_PersistsAndReturnsInPull()
    {
        // Arrange
        var now = DateTime.UtcNow;
        var empId = "emp-sync-1";
        var attId = "att-sync-1";
        var payId = "pay-sync-1";

        var pushReq = new SyncPushRequest
        {
            Changes =
            [
                new SyncChangeItem
                {
                    EntityType = "employee",
                    EntityId = empId,
                    Operation = "update",
                    Payload = JsonSerializer.SerializeToElement(new
                    {
                        Id = empId,
                        Name = "Dinesh Verma",
                        DailyWageRate = 450m,
                        JoiningDate = "2026-01-01",
                        EmployeeType = "labour",
                        IsActive = false,
                        LeftDate = "2026-02-20",
                        LeaveReason = "Found city job",
                        IsDeleted = false,
                        CreatedAt = now.AddDays(-10),
                        UpdatedAt = now
                    })
                },
                new SyncChangeItem
                {
                    EntityType = "attendance",
                    EntityId = attId,
                    Operation = "create",
                    Payload = JsonSerializer.SerializeToElement(new
                    {
                        Id = attId,
                        EmployeeId = empId,
                        AttendanceDate = "2026-02-19",
                        Status = "present",
                        OvertimeHours = 1.5m,
                        CreatedAt = now,
                        UpdatedAt = now
                    })
                },
                new SyncChangeItem
                {
                    EntityType = "employee_payment",
                    EntityId = payId,
                    Operation = "create",
                    Payload = JsonSerializer.SerializeToElement(new
                    {
                        Id = payId,
                        EmployeeId = empId,
                        PaymentDate = "2026-02-20",
                        Amount = 900m,
                        PaymentMode = "cash",
                        PaymentType = "wage",
                        Notes = "Final settlement",
                        CreatedAt = now,
                        UpdatedAt = now
                    })
                }
            ]
        };

        // Act
        var pushResult = await _controller.Push(pushReq);

        // Assert Push
        var okPush = pushResult.Result as OkObjectResult;
        okPush.Should().NotBeNull();
        var pushResp = (okPush!.Value as ApiResponse<SyncPushResponse>)!.Data!;
        pushResp.Conflicts.Should().BeEmpty();
        pushResp.Accepted.Should().BeEquivalentTo([empId, attId, payId]);

        var savedEmp = await _context.Employees.FindAsync(empId);
        savedEmp.Should().NotBeNull();
        savedEmp!.IsActive.Should().BeFalse();
        savedEmp.LeftDate.Should().Be(new DateOnly(2026, 2, 20));
        savedEmp.LeaveReason.Should().Be("Found city job");
        savedEmp.IsDeleted.Should().BeFalse();

        var savedAtt = await _context.Attendances.FindAsync(attId);
        savedAtt.Should().NotBeNull();
        savedAtt!.Status.Should().Be("present");

        var savedPay = await _context.EmployeePayments.FindAsync(payId);
        savedPay.Should().NotBeNull();
        savedPay!.Amount.Should().Be(900m);

        // Act Pull
        var pullResult = await _controller.Pull(now.AddMinutes(-5));
        var okPull = pullResult.Result as OkObjectResult;
        okPull.Should().NotBeNull();
        var json = JsonSerializer.Serialize(okPull!.Value);
        json.Should().Contain(empId);
        json.Should().Contain("Found city job");
        json.Should().Contain(attId);
        json.Should().Contain(payId);
    }

    [Fact]
    public async Task Push_DeleteEmployeeOperation_SetsIsDeletedTrue()
    {
        // Arrange
        var emp = new Employee
        {
            Id = "emp-sync-del",
            Name = "Old Record",
            DailyWageRate = 400m,
            EmployeeType = "labour",
            IsActive = true,
            IsDeleted = false,
            UpdatedAt = DateTime.UtcNow.AddHours(-1)
        };
        _context.Employees.Add(emp);
        await _context.SaveChangesAsync();

        var pushReq = new SyncPushRequest
        {
            Changes =
            [
                new SyncChangeItem
                {
                    EntityType = "employee",
                    EntityId = emp.Id,
                    Operation = "delete",
                    Payload = JsonSerializer.SerializeToElement(new
                    {
                        Id = emp.Id,
                        Name = emp.Name,
                        DailyWageRate = 400m,
                        EmployeeType = "labour",
                        UpdatedAt = DateTime.UtcNow
                    })
                }
            ]
        };

        // Act
        var pushResult = await _controller.Push(pushReq);

        // Assert
        var okPush = pushResult.Result as OkObjectResult;
        okPush.Should().NotBeNull();
        var saved = await _context.Employees.FindAsync(emp.Id);
        saved.Should().NotBeNull();
        saved!.IsDeleted.Should().BeTrue();
        saved.IsActive.Should().BeFalse();
    }
}
