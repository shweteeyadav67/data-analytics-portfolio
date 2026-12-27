"""Repeatable verification for the Employee Salary Management System.

Project by Shweta Yadav. Run: python test_employee_salary_system.py
Only the Python standard library is required. All cases use fresh test data.
The JSON and CSV reports contain observed results from this execution.
"""

import contextlib
import copy
import csv
import io
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
from unittest.mock import patch
from decimal import Decimal


HERE = Path(__file__).resolve().parent
PROJECT_DIR = HERE if (HERE / "employee_salary_system.py").is_file() else HERE.parent
sys.path.insert(0, str(PROJECT_DIR))
import employee_salary_system as app


RESULTS = []
CASE_OUTPUT = []


def require(condition, message):
    """Raise an assertion with a useful diagnosis when an observed result is wrong."""
    if not condition:
        raise AssertionError(message)


def invoke(function, employees, answers=()):
    """Run a real module with scripted responses and retain its actual console output."""
    responses = iter(answers)
    console = io.StringIO()

    def answer(prompt=""):
        value = next(responses)
        print(prompt + value)
        return value

    with contextlib.redirect_stdout(console), patch("builtins.input", side_effect=answer):
        result = function(employees)
    text = console.getvalue()
    CASE_OUTPUT.append(text)
    return result, text


def run_case(category, title, setup, action, expected, function):
    """Execute one check and record its independently stated expected and observed results."""
    case_id = f"T{len(RESULTS) + 1:03d}"
    CASE_OUTPUT.clear()
    try:
        actual = function()
        status = "PASS"
    except Exception as error:
        actual = f"{type(error).__name__}: {error}"
        status = "FAIL"
    screenshot_refs = {
        "T013": "E09_Numeric_Validation", "T016": "E01_Add_Employee",
        "T017": "E10_Duplicate_ID", "T019": "E09_Numeric_Validation",
        "T020": "E02_View_All", "T021": "E14_Empty_Data", "T023": "E03_Search_Name",
        "T025": "E11_Missing_Search", "T028": "E04_Calculate_Salary",
        "T031": "E05_Salary_Analysis", "T032": "E05_Salary_Analysis",
        "T036": "E14_Empty_Data", "T037": "E06_Department_IT", "T042": "E06_Department_IT",
        "T043": "E12_Empty_Department", "T044": "E14_Empty_Data",
        "T045": "E07a_Update_Before and E07b_Update_After",
        "T055": "E08b_Delete_Confirm", "T056": "E08a_Delete_Cancel",
        "T058": "E14_Empty_Data", "T062": "E13_Invalid_Menu_Exit", "T063": "E01 to E08",
    }
    related = screenshot_refs.get(case_id, "")
    evidence = f"test_results.json entry {case_id}"
    if related:
        evidence += f"; related module screenshots {related}"
    RESULTS.append({
        "id": case_id, "category": category, "title": title,
        "setup": setup, "action": action, "expected": expected,
        "actual": actual, "status": status,
        "evidence": evidence,
        "console_output": "\n".join(CASE_OUTPUT),
    })
    print(f"{case_id} {status} {title}")


def record(employee_id, net, name=None, department="Test"):
    """Build a seven-field test employee whose basic salary equals the chosen net."""
    return {"employee_id": employee_id, "name": name or employee_id,
            "department": department, "basic_salary": Decimal(net),
            "allowance": Decimal("0"), "bonus": Decimal("0"), "deduction": Decimal("0")}


def seed_integrity():
    """Check every starter field against a separate transcription of the supplied dataset."""
    expected = [
        ("E101", "Example Person 101", "Sales", "35000", "5000", "3000", "2000"),
        ("E102", "Example Person 102", "HR", "40000", "4000", "3500", "1500"),
        ("E103", "Example Person 103", "IT", "50000", "6000", "4000", "3000"),
        ("E104", "Example Person 104", "IT", "62000", "7000", "5000", "4000"),
        ("E105", "Example Person 105", "Finance", "28000", "3000", "1500", "1200"),
        ("E106", "Example Person 106", "Sales", "24000", "2500", "1000", "800"),
        ("E107", "Example Person 107", "IT", "45000", "5000", "2500", "2500"),
        ("E108", "Example Person 108", "HR", "30000", "3500", "2000", "1500"),
        ("E109", "Example Person 109", "Operations", "55000", "6000", "4500", "3500"),
        ("E110", "Example Person 110", "Finance", "38000", "4000", "2000", "1800"),
    ]
    keys = ("employee_id", "name", "department", "basic_salary", "allowance", "bonus", "deduction")
    employees = app.load_seed_data()
    actual = [tuple(str(employee[key]) for key in keys) for employee in employees]
    require(actual == expected, f"Starter data differs: {actual}")
    require(all(set(employee) == set(keys) for employee in employees), "Unexpected stored field")
    require(len({employee["employee_id"] for employee in employees}) == 10, "Duplicate seed ID")
    require(all(isinstance(employee[key], Decimal) for employee in employees for key in keys[3:]),
            "A numeric component is not Decimal")
    return "All 10 records match all seven supplied values; 10 unique IDs; all 40 components are Decimal."


def fresh_seed_copy():
    """Confirm that one session cannot modify the next session's starting collection."""
    first = app.load_seed_data()
    first[0]["bonus"] = Decimal("9999")
    first.pop()
    second = app.load_seed_data()
    require(len(second) == 10 and second[0]["bonus"] == Decimal("3000"), "Seed state leaked")
    return "Second load contains 10 records and E101 bonus 3000 after the first list was changed."


def all_salary_pairs():
    """Check the two formulas independently for all ten supplied employees."""
    expected = [(43000, 41000), (47500, 46000), (60000, 57000), (74000, 70000),
                (32500, 31300), (27500, 26700), (52500, 50000), (35500, 34000),
                (65500, 62000), (44000, 42200)]
    actual = [app.calculate_salary(employee) for employee in app.load_seed_data()]
    require(actual == expected, f"Incorrect salary pairs: {actual}")
    return "; ".join(f"E{101 + index}: gross {gross}, net {net}" for index, (gross, net) in enumerate(actual))


def precise_pennies():
    """Verify exact decimal arithmetic rather than binary float approximation."""
    employee = record("P1", "0.10")
    employee.update(allowance=Decimal("0.20"), bonus=Decimal("0.03"), deduction=Decimal("0.02"))
    gross, net = app.calculate_salary(employee)
    require((gross, net) == (Decimal("0.33"), Decimal("0.31")), "Penny arithmetic failed")
    return f"Gross {gross}; net {net}; both are Decimal."


def no_stored_totals():
    """Ensure calculation and analysis leave the seven-field records untouched."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    app.calculate_salary(employees[0])
    app.summarize_salaries(employees)
    require(employees == before, "Calculation changed source records")
    require(all(len(employee) == 7 for employee in employees), "Derived fields were stored")
    return "Every record remains identical to its pre-calculation value and has exactly seven keys."


def accepted_amounts():
    """Check zero, integer, pennies, surrounding spaces and the documented maximum."""
    values = {"0": "0.00", "40000": "40000.00", " 12.5 ": "12.50",
              "12.34": "12.34", "999999999999.99": "999999999999.99"}
    actual = {text: str(app.parse_amount(text)) for text in values}
    require(actual == values, f"Valid input mismatch: {actual}")
    return str(actual)


def reject_amounts(values, required_message=None):
    """Confirm each supplied bad amount raises ValueError without returning a number."""
    messages = []
    for value in values:
        try:
            app.parse_amount(value)
        except ValueError as error:
            message = str(error)
            if required_message:
                require(required_message in message, f"Unhelpful message for {value}: {message}")
            messages.append(f"{value!r}: {message}")
        else:
            raise AssertionError(f"Invalid amount {value!r} was accepted")
    return " | ".join(messages)


def retry_amount():
    """Exercise repeated real input validation before a correct amount is entered."""
    responses = ["forty thousand", "-5000", "NaN", "40000.50"]
    console = io.StringIO()
    with contextlib.redirect_stdout(console), patch("builtins.input", side_effect=responses):
        amount = app.read_amount("Basic Salary")
    output = console.getvalue()
    CASE_OUTPUT.append(output)
    require(amount == Decimal("40000.50"), f"Wrong result {amount}")
    require(output.count("Invalid entry.") == 3, "Wrong retry count")
    return f"Three error messages were printed; read_amount returned Decimal('{amount}')."


def retry_text():
    """Check blank and whitespace-only text retry without retaining outer whitespace."""
    console = io.StringIO()
    with contextlib.redirect_stdout(console), patch("builtins.input", side_effect=["", "   ", "  Sales  "]):
        value = app.read_non_empty("Department: ")
    CASE_OUTPUT.append(console.getvalue())
    require(value == "Sales" and console.getvalue().count("cannot be blank") == 2, "Blank handling failed")
    return "Two blank-field messages; returned text is 'Sales'."


def money_display():
    """Test grouping and explicit rounding at the display boundary."""
    values = [("46020", "£46,020.00"), ("1.005", "£1.01"), ("-1.005", "£-1.01"), ("0", "£0.00")]
    actual = [(number, app.format_money(Decimal(number))) for number, expected in values]
    require(actual == values, f"Incorrect money formatting: {actual}")
    return str(actual)


def add_success():
    """Add the brief's example and check its saved components and printed totals."""
    employees = app.load_seed_data()
    _, output = invoke(app.add_employee, employees, ["e111", "Ellie Robertson", "IT", "48000", "5500", "3000", "2600"])
    employee = app.find_employee_by_id(employees, "E111")
    require(len(employees) == 11 and employee is not None, "Employee not added")
    require(app.calculate_salary(employee) == (Decimal("56500"), Decimal("53900")), "New salary wrong")
    require("added successfully" in output and "£56,500.00" in output and "£53,900.00" in output,
            "Confirmation missing")
    return "11 employees; E111 stored; gross £56,500.00 and net £53,900.00 shown in confirmation."


def duplicate_add():
    """Reject the same ID with different case and surrounding spaces."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    _, output = invoke(app.add_employee, employees, [" e101 "])
    require(employees == before and "already exists" in output, "Duplicate changed records")
    return "Duplicate E101 rejected; all 10 original records unchanged."


def add_blank_fields():
    """Retry all three required text fields before completing a zero-valued employee."""
    employees = []
    _, output = invoke(app.add_employee, employees,
                       ["", " e111 ", " ", "Ellie Robertson", "", " IT ", "0", "0", "0", "0"])
    require(len(employees) == 1 and output.count("cannot be blank") == 3, "Text retries failed")
    require(employees[0]["employee_id"] == "E111" and employees[0]["department"] == "IT", "Text not normalized")
    require(len(employees[0]) == 7, "Wrong field count")
    return "Three blank inputs retried; E111 added with exactly seven fields and zero gross/net."


def add_bad_components():
    """Prove each of the four salary prompts validates independently."""
    employees = []
    _, output = invoke(app.add_employee, employees,
                       ["E111", "Ellie Robertson", "IT", "text", "48000", "-1", "5500",
                        "Infinity", "3000", "2.345", "2600"])
    require(len(employees) == 1 and output.count("Invalid entry.") == 4, "Not all fields retried")
    require(app.calculate_salary(employees[0])[1] == Decimal("53900"), "Valid replacements not used")
    return "Basic text, negative allowance, infinite bonus and three-place deduction all rejected; valid E111 net £53,900.00."


def view_baseline():
    """Check required columns and every starter employee in the displayed table."""
    _, output = invoke(app.view_all_employees, app.load_seed_data())
    for item in ["ID", "NAME", "DEPARTMENT", "BASIC", "GROSS", "NET", "Employees displayed: 10"]:
        require(item in output, f"Missing table item {item}")
    rows = [line for line in output.splitlines() if line.startswith("E1")]
    require(len(rows) == 10, f"Expected 10 rows, found {len(rows)}")
    require(len({len(row) for row in rows}) == 1, "Table row widths differ")
    return f"All six columns and 10 employees displayed; each employee row is {len(rows[0])} characters wide."


def empty_module(function, phrase):
    """Check an empty collection is handled without any employee prompt."""
    _, output = invoke(function, [])
    require(phrase in output, f"Missing empty-list explanation: {output}")
    return output.strip().splitlines()[-1]


def search_id():
    """Find a full record by a normalized ID."""
    _, output = invoke(app.search_employee, app.load_seed_data(), ["1", " e101 "])
    for value in ["Matches found: 1", "Example Person 101", "Sales", "£35,000.00", "£5,000.00",
                  "£3,000.00", "£2,000.00", "£43,000.00", "£41,000.00"]:
        require(value in output, f"Missing record detail: {value}")
    return "E101 found after ' e101 '; all seven fields plus gross £43,000.00 and net £41,000.00 displayed."


def search_name():
    """Find the supplied full name without case sensitivity."""
    _, output = invoke(app.search_employee, app.load_seed_data(), ["2", " example person 102 "])
    require("Example Person 102" in output and "E102" in output and "Matches found: 1" in output,
            "Case-insensitive full name lookup failed")
    return "Lowercase 'example person 102' matches Example Person 102, E102, with net £46,000.00."


def duplicate_names():
    """Return all exact-name matches rather than silently dropping a second employee."""
    employees = [record("N1", "30000", "Alex Smith"), record("N2", "40000", "Alex Smith")]
    _, output = invoke(app.search_employee, employees, ["2", "ALEX SMITH"])
    require("Matches found: 2" in output and "N1" in output and "N2" in output, "One name match lost")
    return "Both Alex Smith records N1 and N2 displayed; Matches found: 2."


def search_missing():
    """Check both supported search modes explain no-match results."""
    for responses in (["1", "E999"], ["2", "Unknown Employee"], ["2", "Example"]):
        _, output = invoke(app.search_employee, app.load_seed_data(), responses)
        require("No employee matched your search." in output, "No-match message absent")
    return "Missing ID, unknown full name and partial name each give 'No employee matched your search.'"


def search_selector_retry():
    """Retry invalid search modes and blank search queries."""
    _, output = invoke(app.search_employee, app.load_seed_data(), ["x", "", "1", "", "E102"])
    require(output.count("Invalid choice.") == 2 and "cannot be blank" in output and "Example Person 102" in output,
            "Search selector/query retries failed")
    return "Two invalid search choices and one blank ID retried; E102 then displayed."


def calculate_block():
    """Check the annual payslip labels, monetary values and multiline presentation."""
    _, output = invoke(app.calculate_employee_salary, app.load_seed_data(), ["E101"])
    labels = ["Basic Salary", "Allowance", "Bonus", "Gross Salary", "Deduction", "Net Salary"]
    positions = [output.index(label) for label in labels]
    require(positions == sorted(positions), "Payslip order incorrect")
    require("£43,000.00" in output and "£41,000.00" in output and "Annual salary breakdown" in output,
            "Payslip values missing")
    return "E101 breakdown shows basic 35000, allowance 5000, bonus 3000, gross 43000, deduction 2000, net 41000."


def missing_action(function, answers, phrase):
    """Run a missing-ID action and ensure the shared collection remains unchanged."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    _, output = invoke(function, employees, answers)
    require(phrase in output and employees == before, "Missing-ID action changed data or hid the error")
    return output.strip().splitlines()[-1] + " All 10 records unchanged."


def baseline_stats():
    """Compare every required company statistic with the independent brief values."""
    summary = app.summarize_salaries(app.load_seed_data())
    expected = {"count": 10, "total": Decimal("460200"), "average": Decimal("46020"),
                "highest": Decimal("70000"), "lowest": Decimal("26700"),
                "above_50000": 3, "below_30000": 1}
    require(all(summary[key] == value for key, value in expected.items()), f"Wrong statistics: {summary}")
    require([employee["employee_id"] for employee in summary["highest_employees"]] == ["E104"], "Wrong highest earner")
    require([employee["employee_id"] for employee in summary["lowest_employees"]] == ["E106"], "Wrong lowest earner")
    return "10 employees; total 460200; average 46020; E104 highest 70000; E106 lowest 26700; >50000 count 3; <30000 count 1."


def printed_stats():
    """Verify that the analysis menu output exposes all six answers."""
    _, output = invoke(app.salary_analysis, app.load_seed_data())
    for text in ["£460,200.00", "£46,020.00", "£70,000.00", "£26,700.00", "Example Person 104 (E104)",
                 "Example Person 106 (E106)", "Earning more than £50,000      : 3", "Earning less than £30,000      : 1"]:
        require(text in output, f"Missing analysis output {text}")
    return "Actual module output contains all six brief figures and both named salary holders."


def strict_boundaries():
    """Place employees immediately below, on and above both strict thresholds."""
    amounts = ["29999.99", "30000", "30000.01", "49999.99", "50000", "50000.01"]
    summary = app.summarize_salaries([record(f"B{index}", amount) for index, amount in enumerate(amounts)])
    require(summary["above_50000"] == 1 and summary["below_30000"] == 1, "Inclusive boundary used")
    require(summary["total"] == Decimal("240000.00") and summary["average"] == Decimal("40000"), "Boundary total wrong")
    return "Exactly one employee above 50000 and one below 30000; exact 30000 and 50000 excluded; total 240000; average 40000."


def tied_extremes():
    """Check analysis keeps both tied minimum and maximum employees."""
    employees = [record("L1", "30000", "Low One"), record("L2", "30000", "Low Two"),
                 record("H1", "60000", "High One"), record("H2", "60000", "High Two")]
    summary = app.summarize_salaries(employees)
    require([employee["employee_id"] for employee in summary["highest_employees"]] == ["H1", "H2"], "Highest tie lost")
    require([employee["employee_id"] for employee in summary["lowest_employees"]] == ["L1", "L2"], "Lowest tie lost")
    _, output = invoke(app.salary_analysis, employees)
    require(all(name in output for name in ["Low One (L1)", "Low Two (L2)", "High One (H1)", "High Two (H2)"]),
            "Tied names missing in output")
    return "Both highest earners H1/H2 and both lowest earners L1/L2 are calculated and printed."


def single_employee():
    """Check singleton statistics have no special-case arithmetic error."""
    summary = app.summarize_salaries([record("S1", "62000")])
    require(summary["count"] == 1 and all(summary[key] == Decimal("62000") for key in ["total", "average", "highest", "lowest"]),
            "Singleton statistics incorrect")
    return "Count 1; total, average, highest and lowest all 62000; same employee appears in both extrema."


def empty_summary():
    """Prove no min, max or division is attempted for an empty workforce."""
    require(app.summarize_salaries([]) is None, "Empty summary should return None")
    message = empty_module(app.salary_analysis, "No employees are available for salary analysis.")
    return "summarize_salaries returned None. " + message


def department_result(department, count, total, average, highest, lowest):
    """Verify one department against its independently specified expected values."""
    employees = app.load_seed_data()
    subset = [employee for employee in employees if employee["department"] == department]
    summary = app.summarize_salaries(subset)
    expected = {"count": count, "total": Decimal(total), "average": Decimal(average),
                "highest": Decimal(highest), "lowest": Decimal(lowest)}
    require(all(summary[key] == value for key, value in expected.items()), f"Wrong department stats {summary}")
    _, output = invoke(app.department_analysis, employees, [department])
    require(f"Number of Employees           : {count}" in output, "Count not printed")
    for value in [total, average, highest, lowest]:
        require(app.format_money(Decimal(value)) in output, f"Missing department value {value}")
    return f"{department}: count {count}, total {summary['total']}, average {summary['average']}, highest {summary['highest']}, lowest {summary['lowest']}."


def department_case():
    """Accept surrounding spaces and a different department capitalisation."""
    _, output = invoke(app.department_analysis, app.load_seed_data(), ["  iT  "])
    require("£177,000.00" in output and "Number of Employees           : 3" in output, "Case-insensitive department failed")
    return "Input '  iT  ' selects 3 IT employees with total £177,000.00."


def missing_department():
    """Handle an unknown department without dividing by zero."""
    _, output = invoke(app.department_analysis, app.load_seed_data(), ["Legal"])
    require("No employees found in department 'Legal'." in output, "Unknown department message absent")
    return "No employees found in department 'Legal'. No calculation error."


def update_bonus():
    """Change one bonus and confirm salary output, changed state and untouched fields."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees[0])
    _, output = invoke(app.update_employee, employees, ["E101", "4", "10000"])
    after = employees[0]
    require(after["bonus"] == Decimal("10000"), "Bonus not updated")
    require(all(after[key] == before[key] for key in before if key != "bonus"), "Another field changed")
    for text in ["BEFORE UPDATE", "AFTER UPDATE", "£41,000.00", "£48,000.00", "£50,000.00"]:
        require(text in output, f"Missing before/after detail {text}")
    return "Only E101 bonus changed from 3000 to 10000; gross 43000 to 50000 and net 41000 to 48000 displayed."


def update_department():
    """Confirm shared-list department changes immediately affect both affected groups."""
    employees = app.load_seed_data()
    _, output = invoke(app.update_employee, employees, ["E101", "1", "HR"])
    hr = app.summarize_salaries([employee for employee in employees if employee["department"] == "HR"])
    sales = app.summarize_salaries([employee for employee in employees if employee["department"] == "Sales"])
    require(hr["count"] == 3 and hr["total"] == Decimal("121000"), "New HR group incorrect")
    require(sales["count"] == 1 and sales["total"] == Decimal("26700"), "Old Sales group incorrect")
    require(app.calculate_salary(employees[0])[1] == Decimal("41000"), "Department edit changed salary")
    return "E101 moved to HR; HR count 3 total 121000; Sales count 1 total 26700; E101 net remains 41000."


def update_component(choice, field, value, expected_gross, expected_net):
    """Verify one component selection changes only its own stored value."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees[0])
    invoke(app.update_employee, employees, ["E101", choice, value])
    after = employees[0]
    require(after[field] == Decimal(value), f"{field} not updated")
    require(all(after[key] == before[key] for key in before if key != field), "Unexpected secondary change")
    gross, net = app.calculate_salary(after)
    require((gross, net) == (Decimal(expected_gross), Decimal(expected_net)), "Recalculation incorrect")
    return f"Only {field} changed to {value}; E101 gross {gross}, net {net}; ID and name unchanged."


def update_retry():
    """Keep the update menu and amount prompt active through invalid entries."""
    employees = app.load_seed_data()
    _, output = invoke(app.update_employee, employees, ["E101", "0", "x", "4", "-5", "bad", "5000"])
    require(output.count("Invalid choice.") == 2 and output.count("Invalid entry.") == 2, "Wrong retry behaviour")
    require(employees[0]["bonus"] == Decimal("5000") and app.calculate_salary(employees[0])[1] == Decimal("43000"),
            "Final valid bonus not applied")
    return "Two invalid menu choices and two invalid bonus values retried; bonus 5000 applied; net 43000."


def update_cancel():
    """Leave the record untouched when option 6 is chosen."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    _, output = invoke(app.update_employee, employees, ["E101", "6"])
    require(employees == before and "Update cancelled" in output, "Cancelled update changed data")
    return "Update cancelled; all seven E101 fields and every other employee unchanged."


def immutable_identity():
    """Exercise all five update choices without exposing a key/name edit path."""
    employees = app.load_seed_data()
    original_id = employees[0]["employee_id"]
    original_name = employees[0]["name"]
    for choice, value in [("1", "Finance"), ("2", "36000"), ("3", "6000"), ("4", "4000"), ("5", "3000")]:
        invoke(app.update_employee, employees, ["E101", choice, value])
    require(employees[0]["employee_id"] == original_id and employees[0]["name"] == original_name, "Identity was edited")
    require(len(employees[0]) == 7, "Update introduced a new field")
    return "All five allowed fields updated; employee_id remains E101 and name remains Example Person 101; seven fields retained."


def delete_confirm():
    """Show the record before deletion and remove it after an explicit confirmation."""
    employees = app.load_seed_data()
    _, output = invoke(app.delete_employee, employees, ["E101", "YES"])
    require(len(employees) == 9 and app.find_employee_by_id(employees, "E101") is None, "Record not removed")
    require(output.index("Example Person 101") < output.index("Type YES"), "Record was not shown before confirmation")
    require("Employee E101 deleted successfully." in output, "Deletion not confirmed")
    require(app.summarize_salaries(employees)["total"] == Decimal("419200"), "Payroll not recomputed after deletion")
    return "E101 displayed then deleted after YES; 9 employees remain; total net payroll 419200."


def delete_cancel():
    """Treat every answer other than the full word YES as cancellation."""
    for response in ["NO", "", "y", "delete", "maybe"]:
        employees = app.load_seed_data()
        before = copy.deepcopy(employees)
        _, output = invoke(app.delete_employee, employees, ["E101", response])
        require(employees == before and "Deletion cancelled" in output, f"Unexpected deletion for {response!r}")
    return "NO, blank, y, delete and maybe each cancel; all 10 original employees remain in every case."


def delete_case():
    """Accept the confirmed word regardless of capitalisation or outer spaces."""
    employees = app.load_seed_data()
    invoke(app.delete_employee, employees, [" e101 ", " yEs "])
    require(len(employees) == 9 and app.find_employee_by_id(employees, "E101") is None, "Normalized YES failed")
    return "Input ID ' e101 ' and confirmation ' yEs ' delete E101; 9 employees remain."


def negative_net():
    """Keep the brief's arithmetic when a valid deduction exceeds gross salary."""
    employees = []
    _, output = invoke(app.add_employee, employees, ["D1", "Deduction Example", "Test", "100", "0", "0", "150"])
    require(app.calculate_salary(employees[0]) == (Decimal("100"), Decimal("-50")), "Negative net silently changed")
    require("deduction exceeds gross salary" in output, "Negative-net note absent")
    return "All four components accepted as nonnegative; gross 100, net -50; explanatory note displayed."


def long_name_table():
    """Verify dynamic widths keep rows aligned when text exceeds the seed lengths."""
    employees = app.load_seed_data()
    employees.append(record("LONG111", "1234567.89", "Alexandra Catherine Wilkinson-Smith", "Research and Development"))
    _, output = invoke(app.view_all_employees, employees)
    rows = [line for line in output.splitlines() if line.startswith("E1") or line.startswith("LONG111")]
    require(len(rows) == 11 and len({len(row) for row in rows}) == 1, "Long text broke table alignment")
    require("Alexandra Catherine Wilkinson-Smith" in output and "Research and Development" in output,
            "Long text truncated")
    name_length = len(employees[-1]["name"])
    return f"11 rows have equal width {len(rows[0])}; the {name_length}-character name and longer department remain complete."


def run_program(lines):
    """Launch a separate interpreter with real stdin/stdout for menu integration tests."""
    child_environment = dict(os.environ)
    child_environment["PYTHONIOENCODING"] = "utf-8"
    result = subprocess.run([sys.executable, str(PROJECT_DIR / "employee_salary_system.py")],
                            input="\n".join(lines) + ("\n" if lines else ""),
                            capture_output=True, text=True, encoding="utf-8", timeout=15,
                            env=child_environment)
    CASE_OUTPUT.append(result.stdout)
    require(result.returncode == 0 and not result.stderr, f"Process failed: {result.returncode} {result.stderr}")
    return result.stdout


def invalid_menu_exit():
    """Check wrong menu choices do not close the process before a valid exit."""
    output = run_program(["x", "0", "10", "", "9"])
    require(output.count("Invalid choice. Enter a number from 1 to 9.") == 4, "Wrong menu retry count")
    require(output.count("EMPLOYEE SALARY MANAGEMENT SYSTEM") == 5 and "Session closed." in output,
            "Menu loop or explicit exit failed")
    return "Four invalid selections retried; menu displayed five times; option 9 exited normally with return code 0."


def full_menu_journey():
    """Drive all eight menu modules in one process and verify shared state along the way."""
    output = run_program([
        "1", "E111", "Ellie Robertson", "IT", "48000", "5500", "3000", "2600",
        "2", "3", "1", "E111", "4", "E111", "5", "6", "it",
        "7", "E111", "4", "4000", "8", "E111", "YES", "5", "9",
    ])
    for marker in ["--- ADD EMPLOYEE ---", "--- ALL EMPLOYEES ---", "--- SEARCH EMPLOYEE ---",
                   "--- CALCULATE SALARY ---", "--- SALARY ANALYSIS ---", "--- DEPARTMENT ANALYSIS ---",
                   "--- UPDATE EMPLOYEE ---", "--- DELETE EMPLOYEE ---"]:
        require(marker in output, f"Menu module missing {marker}")
    for value in ["Employees displayed: 11", "£514,100.00", "£230,900.00", "£54,900.00",
                  "Employee E111 deleted successfully.", "£460,200.00", "Session closed."]:
        require(value in output, f"Lifecycle observation missing: {value}")
    return "All eight modules reached; add total 514100; IT total 230900; updated E111 net 54900; delete restores total 460200; exit code 0."


def eof_exit():
    """Handle an ended input stream as an orderly termination without a traceback."""
    output = run_program([])
    require("Input ended. Session closed" in output and "Traceback" not in output, "EOF termination failed")
    return "Ended stdin closes the session with a clear no-save message; exit code 0 and no traceback."


def keyboard_interrupt():
    """Check the entry point catches an interrupted input request."""
    console = io.StringIO()
    with contextlib.redirect_stdout(console), patch("builtins.input", side_effect=KeyboardInterrupt):
        app.main()
    output = console.getvalue()
    CASE_OUTPUT.append(output)
    require("Input ended. Session closed" in output and "Traceback" not in output, "Interrupt termination failed")
    return "KeyboardInterrupt at the menu is caught; the session closes with no traceback."


def clean_import():
    """Ensure importing helpers for study or tests does not start an interactive menu."""
    result = subprocess.run([sys.executable, "-c", "import employee_salary_system"], cwd=PROJECT_DIR,
                            capture_output=True, text=True, timeout=15)
    require(result.returncode == 0 and result.stdout == "" and result.stderr == "", "Import had side effects")
    return "Import completed with return code 0, empty stdout and empty stderr; no input requested."


def fresh_process():
    """Verify in-memory edits do not persist to a newly launched process."""
    first = run_program(["8", "E101", "YES", "9"])
    second = run_program(["3", "1", "E101", "5", "9"])
    require("deleted successfully" in first and "Example Person 101" in second and "£460,200.00" in second,
            "Fresh process did not restore supplied data")
    return "First process deletes E101; second process reloads E101 and baseline payroll £460,200.00."


def interrupted_add():
    """Confirm a partially entered employee is not appended before all fields validate."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    with contextlib.redirect_stdout(io.StringIO()), patch("builtins.input", side_effect=["E111", "Ellie", EOFError()]):
        try:
            app.add_employee(employees)
        except EOFError:
            pass
    require(employees == before, "Partially entered record was stored")
    return "Input ended during department entry; no partial employee was appended; all 10 original records unchanged."


def interrupted_update():
    """Confirm an update does not mutate the record before a new value is accepted."""
    employees = app.load_seed_data()
    before = copy.deepcopy(employees)
    with contextlib.redirect_stdout(io.StringIO()), patch("builtins.input", side_effect=["E101", "4", EOFError()]):
        try:
            app.update_employee(employees)
        except EOFError:
            pass
    require(employees == before, "Interrupted update changed data")
    return "Input ended before a new bonus was accepted; all original records unchanged."


def repeating_average():
    """Retain a repeating average in calculations and round only its displayed result."""
    employees = [record("A1", "1.00"), record("A2", "1.00"), record("A3", "2.00")]
    summary = app.summarize_salaries(employees)
    require(summary["total"] == Decimal("4.00") and summary["average"] > Decimal("1.33"), "Average rounded too early")
    require(app.format_money(summary["average"]) == "£1.33", "Displayed average wrong")
    return f"Total 4.00; unrounded Decimal average {summary['average']}; displayed average £1.33."


def blank_department_retry():
    """Retry an empty department query rather than treating it as a real department."""
    _, output = invoke(app.department_analysis, app.load_seed_data(), [" ", "IT"])
    require("cannot be blank" in output and "£177,000.00" in output, "Department blank handling failed")
    return "Blank department retried; subsequent IT selection displays net total £177,000.00."


def main():
    """Run the documented test catalogue and write reports beside the test script."""
    run_case("Data", "Exact starter data and seven-field schema", "Fresh seed list", "Compare every field and numeric type", "10 supplied records, seven fields each and 10 unique IDs", seed_integrity)
    run_case("Data", "Independent seed loads", "Two separate calls to load_seed_data", "Change and shorten the first list", "Second list remains at the original 10 records", fresh_seed_copy)
    run_case("Calculation", "All ten gross and net salary pairs", "Fresh starter data", "Calculate every record", "All ten independent expected pairs match", all_salary_pairs)
    run_case("Calculation", "Exact penny arithmetic", "Components 0.10, 0.20, 0.03, 0.02", "Calculate gross and net", "Gross 0.33 and net 0.31 exactly", precise_pennies)
    run_case("Data", "Calculated salaries never stored", "Deep copy of starter data", "Call calculation and summary helpers", "All records unchanged with seven fields", no_stored_totals)
    run_case("Validation", "Valid monetary formats and maximum", "Zero, integer, penny and maximum inputs", "Call parse_amount on each valid input", "Exact Decimal values with two decimal places", accepted_amounts)
    run_case("Validation", "Reject text and blank numeric values", "bad, blank and whitespace inputs", "Parse each invalid input", "ValueError with a numeric-entry message", lambda: reject_amounts(["bad", "", "  "], "Enter a number"))
    run_case("Validation", "Reject negative components", "-1 and -0.01 inputs", "Parse negative amounts", "ValueError explaining components cannot be negative", lambda: reject_amounts(["-1", "-0.01"], "cannot be negative"))
    run_case("Validation", "Reject nonfinite amounts", "NaN, sNaN, Infinity and -Infinity", "Parse each nonfinite value", "ValueError explaining a finite number is required", lambda: reject_amounts(["NaN", "sNaN", "Infinity", "-Infinity"], "finite number"))
    run_case("Validation", "Reject more than two decimal places", "1.001 and 40000.000", "Parse both values", "ValueError explaining at most two decimal places", lambda: reject_amounts(["1.001", "40000.000"], "at most two"))
    run_case("Validation", "Reject unsupported monetary notation", "40,000; £40000; 4e4; +40000; .50", "Parse the unsupported forms", "All rejected with readable errors", lambda: reject_amounts(["40,000", "£40000", "4e4", "+40000", ".50"]))
    run_case("Validation", "Reject amount above documented maximum", "1000000000000 input", "Parse the amount", "Maximum-amount ValueError", lambda: reject_amounts(["1000000000000"], "maximum amount"))
    run_case("Validation", "Retry invalid monetary input", "Text, negative, NaN then 40000.50", "Call read_amount", "Three errors then Decimal 40000.50", retry_amount)
    run_case("Validation", "Retry and strip required text", "Blank, whitespace then padded Sales", "Call read_non_empty", "Two retries then Sales without outer spaces", retry_text)
    run_case("Formatting", "GBP display and half-up rounding", "46020, 1.005, -1.005 and 0", "Call format_money", "Grouped pounds with two decimals and correct half-up rounding", money_display)
    run_case("Add", "Add supplied Ellie Robertson example", "10 starter employees", "Add E111 with 48000,5500,3000,2600", "11 employees; gross 56500; net 53900", add_success)
    run_case("Add", "Reject duplicate ID after normalization", "10 starter employees", "Add ID ' e101 '", "Duplicate rejected without changing any record", duplicate_add)
    run_case("Add", "Retry blank text fields while adding", "Empty employee list", "Use blank ID, name and department before valid values", "Three retries and one complete zero-salary employee", add_blank_fields)
    run_case("Add", "Validate all four component prompts", "Empty employee list", "Give one invalid value at each amount prompt", "Four retries and E111 net 53900", add_bad_components)
    run_case("View", "Aligned table with required columns", "10 starter employees", "Run View All", "Six required columns, 10 aligned rows", view_baseline)
    run_case("View", "View empty collection", "Empty employee list", "Run View All", "Clear no-employees message without prompts", lambda: empty_module(app.view_all_employees, "No employees are available to display."))
    run_case("Search", "Search ID with case and spaces", "10 starter employees", "Choose ID then ' e101 '", "E101 full record and derived salaries", search_id)
    run_case("Search", "Case-insensitive full-name search", "10 starter employees", "Search ' example person 102 '", "E102 Example Person 102 found", search_name)
    run_case("Search", "Return every duplicate-name match", "Two Alex Smith records with unique IDs", "Search ALEX SMITH", "Both IDs displayed", duplicate_names)
    run_case("Search", "Missing and partial-name searches", "10 starter employees", "Search E999, Unknown Employee and Example", "Clear no-match message for each query", search_missing)
    run_case("Search", "Retry invalid search choice and blank query", "10 starter employees", "Enter x, blank, mode1, blank ID, E102", "Two choice retries and one blank retry then success", search_selector_retry)
    run_case("Search", "Search empty collection", "Empty employee list", "Run Search", "Clear no-employees message without prompts", lambda: empty_module(app.search_employee, "No employees are available to search."))
    run_case("Calculation", "Readable full salary breakdown", "10 starter employees", "Calculate E101", "All components in order; gross 43000 and net 41000", calculate_block)
    run_case("Calculation", "Calculate missing ID", "10 starter employees", "Calculate E999", "ID not found; records unchanged", lambda: missing_action(app.calculate_employee_salary, ["E999"], "Employee ID not found."))
    run_case("Calculation", "Calculate from empty collection", "Empty employee list", "Run Calculate Salary", "Clear no-employees message", lambda: empty_module(app.calculate_employee_salary, "No employees are available for salary calculation."))
    run_case("Salary analysis", "Every baseline workforce statistic", "10 exact starter employees", "Call summarize_salaries", "Total460200, average46020, high70000, low26700, strict counts3 and1", baseline_stats)
    run_case("Salary analysis", "Workforce module prints every result", "10 exact starter employees", "Run Salary Analysis", "All six answers and named salary holders printed", printed_stats)
    run_case("Salary analysis", "Strict boundaries at both thresholds", "Six salaries around 30000 and 50000 by one penny", "Summarize boundary records", "Above count1; below count1; exact thresholds excluded", strict_boundaries)
    run_case("Salary analysis", "All tied highest and lowest holders", "Two employees at30000 and two at60000", "Summarize and print analysis", "Both high and both low holders included", tied_extremes)
    run_case("Salary analysis", "One employee summary", "One employee on62000", "Summarize singleton list", "Count1; total/average/highest/lowest all62000", single_employee)
    run_case("Salary analysis", "Empty workforce analysis", "Empty employee list", "Run summary and Salary Analysis", "None summary and clear empty message, no division", empty_summary)
    departments = [
        ("IT", 3, "177000", "59000", "70000", "50000"),
        ("HR", 2, "80000", "40000", "46000", "34000"),
        ("Sales", 2, "67700", "33850", "41000", "26700"),
        ("Finance", 2, "73500", "36750", "42200", "31300"),
        ("Operations", 1, "62000", "62000", "62000", "62000"),
    ]
    for values in departments:
        run_case("Department", f"{values[0]} baseline results", "10 starter employees", f"Select {values[0]}",
                 f"Count{values[1]}, total{values[2]}, average{values[3]}, highest{values[4]}, lowest{values[5]}",
                 lambda values=values: department_result(*values))
    run_case("Department", "Department capitalization and spaces", "10 starter employees", "Select '  iT  '", "3 IT employees; total177000", department_case)
    run_case("Department", "Department with no employees", "10 starter employees", "Select Legal", "Clear no-employees message; no division by zero", missing_department)
    run_case("Department", "Department analysis on empty collection", "Empty employee list", "Run Department Analysis", "Clear no-employees message before prompting", lambda: empty_module(app.department_analysis, "No employees are available for department analysis."))
    run_case("Update", "Bonus-only edit and fresh before-after pay", "E101 at bonus3000 and net41000", "Update bonus to10000", "Only bonus changes; gross50000 and net48000", update_bonus)
    run_case("Update", "Department edit affects group analysis", "E101 in Sales", "Update department to HR", "HR count3 total121000; Sales count1 total26700", update_department)
    run_case("Update", "Basic-salary-only edit", "Starter E101", "Update field2 to36000", "Only basic changes; gross44000 net42000", lambda: update_component("2", "basic_salary", "36000", "44000", "42000"))
    run_case("Update", "Allowance-only edit", "Starter E101", "Update field3 to6000", "Only allowance changes; gross44000 net42000", lambda: update_component("3", "allowance", "6000", "44000", "42000"))
    run_case("Update", "Deduction-only edit", "Starter E101", "Update field5 to2500", "Only deduction changes; gross43000 net40500", lambda: update_component("5", "deduction", "2500", "43000", "40500"))
    run_case("Update", "Retry invalid update selection and amount", "Starter E101", "Choices0,x,4 then amounts-5,bad,5000", "Four retries; valid bonus5000 gives net43000", update_retry)
    run_case("Update", "Cancel update", "10 starter employees", "Select E101 then field6", "No stored values change", update_cancel)
    run_case("Update", "Update missing ID", "10 starter employees", "Select E999", "Clear missing-ID message; no changes", lambda: missing_action(app.update_employee, ["E999"], "Employee ID not found. No record was updated."))
    run_case("Update", "Update empty collection", "Empty employee list", "Run Update", "Clear no-employees message", lambda: empty_module(app.update_employee, "No employees are available to update."))
    run_case("Update", "Employee ID and name remain unchanged", "Starter E101", "Apply all five permitted update types", "ID E101 and name Example Person 101 preserved", immutable_identity)
    run_case("Delete", "Confirmed deletion and payroll recalculation", "10 starter employees", "Delete E101 with YES", "Details precede confirmation; 9 remain; total419200", delete_confirm)
    run_case("Delete", "Cancel deletion on non-YES input", "Fresh starter data for each of five responses", "Try NO, blank, y, delete and maybe", "Every response cancels without changing records", delete_cancel)
    run_case("Delete", "Delete missing ID", "10 starter employees", "Delete E999", "Clear missing-ID message; no changes", lambda: missing_action(app.delete_employee, ["E999"], "Employee ID not found. No record was deleted."))
    run_case("Delete", "Delete empty collection", "Empty employee list", "Run Delete", "Clear no-employees message", lambda: empty_module(app.delete_employee, "No employees are available to delete."))
    run_case("Delete", "Normalize deletion ID and confirmation", "10 starter employees", "Delete ' e101 ' with ' yEs '", "E101 removed; 9 records remain", delete_case)
    run_case("Calculation", "Deduction above gross salary", "New D1 with basic100 and deduction150", "Add and display employee", "Net-50 retained with an explanatory note", negative_net)
    run_case("Formatting", "Long names preserve table alignment", "Starter data plus long name and department", "Run View All", "11 equal-width complete rows without truncation", long_name_table)
    run_case("Menu", "Invalid choices retry and option9 exits", "Fresh separate interpreter", "Enter x,0,10,blank,9", "Four retries; clean exit only after9", invalid_menu_exit)
    run_case("Integration", "Full eight-module record lifecycle", "Fresh separate interpreter with starter data", "Add/view/search/calculate/analyse/department/update/delete/exit", "All modules reachable and shared-state totals correct", full_menu_journey)
    run_case("Menu", "Ended input stream", "Fresh process with closed stdin", "Launch without further input", "Clear closure; return code0; no traceback", eof_exit)
    run_case("Menu", "Keyboard interrupt handling", "main with interrupted input", "Raise KeyboardInterrupt at first prompt", "Clean no-save closure without traceback", keyboard_interrupt)
    run_case("Import", "Clean import without menu side effects", "Separate Python interpreter", "Import employee_salary_system", "Return code0; no output or prompts", clean_import)
    run_case("Persistence", "New process resets starter data", "Two separate application sessions", "Delete E101 in first, then search/analyse in second", "Second session restores E101 and total460200", fresh_process)
    run_case("Validation", "Interrupted add does not store a partial record", "10 starter employees", "End input during a new department prompt", "Original list remains unchanged", interrupted_add)
    run_case("Validation", "Interrupted update does not change the record", "10 starter employees", "End input before new bonus value", "Original list remains unchanged", interrupted_update)
    run_case("Calculation", "Repeating average rounded only for display", "Three salaries1,1,2", "Summarize then format average", "Total4; unrounded average retained; display1.33", repeating_average)
    run_case("Department", "Retry blank department query", "10 starter employees", "Enter whitespace then IT", "Blank rejected then IT total177000", blank_department_retry)

    report = {
        "project": "Employee Salary Management System", "byline": "Shweta Yadav",
        "python_version": platform.python_version(), "test_count": len(RESULTS),
        "passed": sum(result["status"] == "PASS" for result in RESULTS),
        "failed": sum(result["status"] == "FAIL" for result in RESULTS), "tests": RESULTS,
    }
    (HERE / "test_results.json").write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    columns = ["id", "category", "title", "setup", "action", "expected", "actual", "status", "evidence"]
    with (HERE / "detailed_test_table.csv").open("w", newline="", encoding="utf-8-sig") as file:
        writer = csv.DictWriter(file, fieldnames=columns, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(RESULTS)
    print(f"\n{report['passed']}/{report['test_count']} passed; {report['failed']} failed.")
    print(f"Python {report['python_version']}. Results written to test_results.json and detailed_test_table.csv.")
    return 1 if report["failed"] else 0


if __name__ == "__main__":
    sys.exit(main())
