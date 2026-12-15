using AgriLedger.API.Controllers;
using AgriLedger.API.Data;
using AgriLedger.API.DTOs;
using AgriLedger.API.Models;
using FluentAssertions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using Xunit;

namespace AgriLedger.Tests;

public class EmployeesControllerTests : IDisposable
{
    private readonly AppDbContext _context;
    private readonly SqliteConnection _connection;
    private readonly EmployeesController _controller;

    public EmployeesControllerTests()
    {
        (_context, _connection) = TestDbContextFactory.CreateInMemoryDbContext();
        _controller = new EmployeesController(_context);
    }

    public void Dispose()
    {
        _context.Dispose();
        _connection.Dispose();
    }

    [Fact]
    public async Task Create_WithValidWorker_ReturnsCreated()
    {
        // Arrange
        var request = new CreateEmployeeRequest
        {
            Name = "Sohan Pal",
            DailyWageRate = 500m,
            EmployeeType = "labour",
            Phone = "9123456780",
            TeamGroup = "Loading"
        };

        // Act
        var result = await _controller.Create(request);

        // Assert
        var createdResult = result.Result as CreatedAtActionResult;
        createdResult.Should().NotBeNull();
        createdResult!.StatusCode.Should().Be(201);

        var apiResponse = createdResult.Value as ApiResponse<EmployeeDetail>;
        apiResponse.Should().NotBeNull();
        apiResponse!.Success.Should().BeTrue();
        apiResponse.Data!.Name.Should().Be("Sohan Pal");
        apiResponse.Data.DailyWageRate.Should().Be(500m);
        apiResponse.Data.EmployeeType.Should().Be("labour");
    }

    [Fact]
    public async Task Create_WithInvalidEmployeeType_ReturnsBadRequest()
    {
        // Arrange
        var request = new CreateEmployeeRequest
        {
            Name = "Unknown Worker",
            DailyWageRate = 400m,
            EmployeeType = "astronaut"
        };

        // Act
        var result = await _controller.Create(request);

        // Assert
        var badRequestResult = result.Result as BadRequestObjectResult;
        badRequestResult.Should().NotBeNull();
        badRequestResult!.StatusCode.Should().Be(400);
    }

    [Fact]
    public async Task GetAll_CalculatesDaysPresentAndBalanceAccurately()
    {
        // Arrange
        var employee = new Employee
        {
            Id = "emp-wage-test",
            Name = "Mohan Lal",
            DailyWageRate = 400m,
            EmployeeType = "labour",
            IsActive = true
        };
        _context.Employees.Add(employee);

        // 2 full days present (400*2 = 800)
        // 1 half day (400*0.5 = 200)
        // Total earned = 1000
        _context.Attendances.AddRange(
            new Attendance { Id = "att1", EmployeeId = employee.Id, AttendanceDate = new DateOnly(2026, 1, 1), Status = "present" },
            new Attendance { Id = "att2", EmployeeId = employee.Id, AttendanceDate = new DateOnly(2026, 1, 2), Status = "present" },
            new Attendance { Id = "att3", EmployeeId = employee.Id, AttendanceDate = new DateOnly(2026, 1, 3), Status = "half_day" }
        );

        // Paid 600
        // Balance due = 1000 - 600 = 400
        _context.EmployeePayments.Add(new EmployeePayment
        {
            Id = "pay1",
            EmployeeId = employee.Id,
            PaymentDate = new DateOnly(2026, 1, 3),
            Amount = 600m,
            PaymentMode = "cash",
            PaymentType = "wage"
        });

        await _context.SaveChangesAsync();

        // Act
        var result = await _controller.GetAll(null, null, null, null);

        // Assert
        var okResult = result.Result as OkObjectResult;
        okResult.Should().NotBeNull();
        var apiResponse = okResult!.Value as ApiResponse<List<EmployeeListItem>>;
        apiResponse.Should().NotBeNull();

        var empItem = apiResponse!.Data!.FirstOrDefault(e => e.Id == employee.Id);
        empItem.Should().NotBeNull();
        empItem!.DaysPresent.Should().Be(2.5m);
        empItem.TotalPaid.Should().Be(600m);
        empItem.Balance.Should().Be(400m);
    }

    [Fact]
    public async Task Delete_SoftDeletesEmployee()
    {
        // Arrange
        var emp = new Employee
        {
            Id = "emp-del-1",
            Name = "Temp Worker",
            EmployeeType = "labour",
            DailyWageRate = 350m,
            IsActive = true
        };
        _context.Employees.Add(emp);
        await _context.SaveChangesAsync();

        // Act
        var result = await _controller.Delete(emp.Id);

        // Assert
        var okResult = result.Result as OkObjectResult;
        okResult.Should().NotBeNull();

        var updated = await _context.Employees.FindAsync(emp.Id);
        updated.Should().NotBeNull();
        updated!.IsActive.Should().BeFalse();
        updated.IsDeleted.Should().BeTrue();

        var getByIdResult = await _controller.GetById(emp.Id);
        getByIdResult.Result.Should().BeOfType<NotFoundObjectResult>();
    }

    [Fact]
    public async Task MarkLeft_SetsInactiveWithDateAndReason_WhilePreservingLedger()
    {
        // Arrange
        var emp = new Employee
        {
            Id = "emp-left-1",
            Name = "Ramesh Kumar",
            EmployeeType = "labour",
            DailyWageRate = 450m,
            IsActive = true,
        };
        _context.Employees.Add(emp);
        _context.Attendances.Add(new Attendance
        {
            Id = "att-left-1",
            EmployeeId = emp.Id,
            AttendanceDate = new DateOnly(2026, 2, 10),
            Status = "present",
        });
        await _context.SaveChangesAsync();

        var req = new MarkEmployeeLeftRequest
        {
            LeftDate = new DateOnly(2026, 2, 15),
            LeaveReason = "गाँव गया / Relocated",
        };

        // Act
        var result = await _controller.MarkLeft(emp.Id, req);

        // Assert
        var okResult = result.Result as OkObjectResult;
        okResult.Should().NotBeNull();
        var detail = (okResult!.Value as ApiResponse<EmployeeDetail>)!.Data!;
        detail.IsActive.Should().BeFalse();
        detail.LeftDate.Should().Be(new DateOnly(2026, 2, 15));
        detail.LeaveReason.Should().Be("गाँव गया / Relocated");

        // Ledger remains accessible for settlement / advance recovery
        var ledgerResult = await _controller.GetLedger(emp.Id, null, null);
        var ledgerOk = ledgerResult.Result as OkObjectResult;
        ledgerOk.Should().NotBeNull();
        var ledger = (ledgerOk!.Value as ApiResponse<EmployeeLedgerResponse>)!.Data!;
        ledger.WageSummary.TotalDaysPresent.Should().Be(1m);
        ledger.WageSummary.GrossEarned.Should().Be(450m);
    }

    [Fact]
    public async Task Rejoin_ReactivatesLeftEmployeeAndClearsExitFields()
    {
        // Arrange
        var emp = new Employee
        {
            Id = "emp-rejoin-1",
            Name = "Suresh Yadav",
            EmployeeType = "driver",
            DailyWageRate = 500m,
            IsActive = false,
            LeftDate = new DateOnly(2026, 1, 20),
            LeaveReason = "Personal reason",
        };
        _context.Employees.Add(emp);
        await _context.SaveChangesAsync();

        // Act
        var result = await _controller.Rejoin(emp.Id, new RejoinEmployeeRequest
        {
            DailyWageRate = 550m,
            Notes = "Rejoined for harvest season",
        });

        // Assert
        var okResult = result.Result as OkObjectResult;
        okResult.Should().NotBeNull();
        var detail = (okResult!.Value as ApiResponse<EmployeeDetail>)!.Data!;
        detail.IsActive.Should().BeTrue();
        detail.LeftDate.Should().BeNull();
        detail.LeaveReason.Should().BeNull();
        detail.DailyWageRate.Should().Be(550m);
        detail.Notes.Should().Be("Rejoined for harvest season");
    }

    [Fact]
    public async Task GetAll_FiltersByIsActiveAndExcludesSoftDeleted()
    {
        // Arrange
        _context.Employees.AddRange(
            new Employee { Id = "emp-a1", Name = "Active Emp", EmployeeType = "labour", DailyWageRate = 400m, IsActive = true, IsDeleted = false },
            new Employee { Id = "emp-l1", Name = "Left Emp", EmployeeType = "labour", DailyWageRate = 400m, IsActive = false, LeftDate = new DateOnly(2026, 2, 1), IsDeleted = false },
            new Employee { Id = "emp-d1", Name = "Deleted Emp", EmployeeType = "labour", DailyWageRate = 400m, IsActive = false, IsDeleted = true }
        );
        await _context.SaveChangesAsync();

        // Act
        var allVisible = await _controller.GetAll(null, null, null, null);
        var onlyLeft = await _controller.GetAll(null, null, null, false);

        // Assert
        var allList = ((allVisible.Result as OkObjectResult)!.Value as ApiResponse<List<EmployeeListItem>>)!.Data!;
        allList.Select(e => e.Id).Should().Contain(new[] { "emp-a1", "emp-l1" });
        allList.Select(e => e.Id).Should().NotContain("emp-d1");

        var leftList = ((onlyLeft.Result as OkObjectResult)!.Value as ApiResponse<List<EmployeeListItem>>)!.Data!;
        leftList.Should().ContainSingle(e => e.Id == "emp-l1");
        leftList.Single().LeftDate.Should().Be(new DateOnly(2026, 2, 1));
    }
}
