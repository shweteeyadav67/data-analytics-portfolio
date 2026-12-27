"""Employee Salary Management System.

Project by Shweta Yadav | PGDA0526 | Python Phase 4 Level 2
Run with Python 3: python employee_salary_system.py
All amounts are annual GBP. Records remain in memory for this session only.
"""

from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
import re


PENNY = Decimal("0.01")
MAX_AMOUNT = Decimal("999999999999.99")


def load_seed_data():
    """Return fresh copies of the ten starter records supplied in the brief."""
    return [
        {"employee_id": "E101", "name": "Example Person 101", "department": "Sales",
         "basic_salary": Decimal("35000"), "allowance": Decimal("5000"),
         "bonus": Decimal("3000"), "deduction": Decimal("2000")},
        {"employee_id": "E102", "name": "Example Person 102", "department": "HR",
         "basic_salary": Decimal("40000"), "allowance": Decimal("4000"),
         "bonus": Decimal("3500"), "deduction": Decimal("1500")},
        {"employee_id": "E103", "name": "Example Person 103", "department": "IT",
         "basic_salary": Decimal("50000"), "allowance": Decimal("6000"),
         "bonus": Decimal("4000"), "deduction": Decimal("3000")},
        {"employee_id": "E104", "name": "Example Person 104", "department": "IT",
         "basic_salary": Decimal("62000"), "allowance": Decimal("7000"),
         "bonus": Decimal("5000"), "deduction": Decimal("4000")},
        {"employee_id": "E105", "name": "Example Person 105", "department": "Finance",
         "basic_salary": Decimal("28000"), "allowance": Decimal("3000"),
         "bonus": Decimal("1500"), "deduction": Decimal("1200")},
        {"employee_id": "E106", "name": "Example Person 106", "department": "Sales",
         "basic_salary": Decimal("24000"), "allowance": Decimal("2500"),
         "bonus": Decimal("1000"), "deduction": Decimal("800")},
        {"employee_id": "E107", "name": "Example Person 107", "department": "IT",
         "basic_salary": Decimal("45000"), "allowance": Decimal("5000"),
         "bonus": Decimal("2500"), "deduction": Decimal("2500")},
        {"employee_id": "E108", "name": "Example Person 108", "department": "HR",
         "basic_salary": Decimal("30000"), "allowance": Decimal("3500"),
         "bonus": Decimal("2000"), "deduction": Decimal("1500")},
        {"employee_id": "E109", "name": "Example Person 109", "department": "Operations",
         "basic_salary": Decimal("55000"), "allowance": Decimal("6000"),
         "bonus": Decimal("4500"), "deduction": Decimal("3500")},
        {"employee_id": "E110", "name": "Example Person 110", "department": "Finance",
         "basic_salary": Decimal("38000"), "allowance": Decimal("4000"),
         "bonus": Decimal("2000"), "deduction": Decimal("1800")},
    ]


def parse_amount(text):
    """Convert plain GBP input to a finite, nonnegative amount with two decimals."""
    text = text.strip()
    try:
        amount = Decimal(text)
    except InvalidOperation:
        raise ValueError("Enter a number such as 40000 or 40000.50.") from None
    if not amount.is_finite():
        raise ValueError("Enter a finite number; NaN and infinity are not allowed.")
    if amount < 0:
        raise ValueError("Salary components cannot be negative.")
    if not re.fullmatch(r"[0-9]+(?:\.[0-9]{1,2})?", text):
        raise ValueError("Use digits and at most two decimal places, without commas or symbols.")
    if amount > MAX_AMOUNT:
        raise ValueError("The maximum amount for one component is 999999999999.99.")
    return amount.quantize(PENNY)


def read_non_empty(prompt):
    """Ask for text until the user enters something other than whitespace."""
    while True:
        value = input(prompt).strip()
        if value:
            return value
        print("This field cannot be blank. Please try again.")


def read_amount(label):
    """Keep asking for a salary component until parse_amount accepts it."""
    while True:
        try:
            return parse_amount(input(f"{label:<16}: "))
        except ValueError as error:
            print(f"Invalid entry. {error} Please try again.")


def calculate_salary(employee):
    """Derive gross and net from components without adding fields to the record."""
    gross_salary = employee["basic_salary"] + employee["allowance"] + employee["bonus"]
    net_salary = gross_salary - employee["deduction"]
    return gross_salary, net_salary


def format_money(amount):
    """Display GBP with commas and two decimals using ROUND_HALF_UP."""
    rounded = amount.quantize(PENNY, rounding=ROUND_HALF_UP)
    return f"£{rounded:,.2f}"


def find_employee_by_id(employees, employee_id):
    """Find an ID without case or surrounding-space differences, or return None."""
    employee_id = employee_id.strip().upper()
    for employee in employees:
        if employee["employee_id"] == employee_id:
            return employee
    return None


def display_employee(employee):
    """Print all seven stored fields and the two freshly calculated salaries."""
    gross_salary, net_salary = calculate_salary(employee)
    print("-" * 54)
    print(f"Employee ID     : {employee['employee_id']}")
    print(f"Employee Name   : {employee['name']}")
    print(f"Department      : {employee['department']}")
    print("Annual salary breakdown in GBP")
    print(f"Basic Salary    : {format_money(employee['basic_salary'])}")
    print(f"Allowance       : {format_money(employee['allowance'])}")
    print(f"Bonus           : {format_money(employee['bonus'])}")
    print(f"Gross Salary    : {format_money(gross_salary)}")
    print(f"Deduction       : {format_money(employee['deduction'])}")
    print(f"Net Salary      : {format_money(net_salary)}")
    if net_salary < 0:
        print("Note: deduction exceeds gross salary; net salary is negative.")
    print("-" * 54)


def summarize_salaries(employees):
    """Calculate net-pay statistics for any nonempty group, including all ties."""
    if not employees:
        return None
    salary_pairs = [(employee, calculate_salary(employee)[1]) for employee in employees]
    net_salaries = [net_salary for employee, net_salary in salary_pairs]
    total = sum(net_salaries, Decimal("0"))
    highest = max(net_salaries)
    lowest = min(net_salaries)
    return {
        "count": len(employees),
        "total": total,
        "average": total / len(employees),
        "highest": highest,
        "lowest": lowest,
        "highest_employees": [employee for employee, net in salary_pairs if net == highest],
        "lowest_employees": [employee for employee, net in salary_pairs if net == lowest],
        "above_50000": sum(net > Decimal("50000") for net in net_salaries),
        "below_30000": sum(net < Decimal("30000") for net in net_salaries),
    }


def employee_labels(employees):
    """Join employee names and IDs so that tied salary holders are all visible."""
    return "; ".join(f"{employee['name']} ({employee['employee_id']})" for employee in employees)


def add_employee(employees):
    """Collect and validate seven fields, then append one complete employee."""
    print("\n--- ADD EMPLOYEE ---")
    employee_id = read_non_empty("Employee ID     : ").upper()
    if find_employee_by_id(employees, employee_id) is not None:
        print(f"Employee ID {employee_id} already exists. No record was added.")
        return
    name = read_non_empty("Employee Name   : ")
    department = read_non_empty("Department      : ")
    basic_salary = read_amount("Basic Salary")
    allowance = read_amount("Allowance")
    bonus = read_amount("Bonus")
    deduction = read_amount("Deduction")
    employee = {
        "employee_id": employee_id,
        "name": name,
        "department": department,
        "basic_salary": basic_salary,
        "allowance": allowance,
        "bonus": bonus,
        "deduction": deduction,
    }
    employees.append(employee)
    print(f"Employee {employee_id} added successfully.")
    display_employee(employee)


def view_all_employees(employees):
    """Show aligned annual basic, gross and net salary columns for every record."""
    print("\n--- ALL EMPLOYEES ---")
    if not employees:
        print("No employees are available to display.")
        return
    headers = ["ID", "NAME", "DEPARTMENT", "BASIC", "GROSS", "NET"]
    rows = []
    for employee in employees:
        gross_salary, net_salary = calculate_salary(employee)
        rows.append([
            employee["employee_id"], employee["name"], employee["department"],
            format_money(employee["basic_salary"]), format_money(gross_salary),
            format_money(net_salary),
        ])
    widths = [max(len(row[column]) for row in [headers] + rows) for column in range(6)]
    print("All amounts are annual GBP.")
    print("  ".join(f"{heading:<{width}}" for heading, width in zip(headers, widths)))
    print("-" * (sum(widths) + 10))
    for row in rows:
        text_columns = [f"{row[column]:<{widths[column]}}" for column in range(3)]
        money_columns = [f"{row[column]:>{widths[column]}}" for column in range(3, 6)]
        print("  ".join(text_columns + money_columns))
    print(f"Employees displayed: {len(employees)}")


def search_employee(employees):
    """Search by ID or exact full name and display every matching record."""
    print("\n--- SEARCH EMPLOYEE ---")
    if not employees:
        print("No employees are available to search.")
        return
    while True:
        choice = input("Search by 1. Employee ID or 2. Employee Name: ").strip()
        if choice in ("1", "2"):
            break
        print("Invalid choice. Enter 1 or 2.")
    if choice == "1":
        employee_id = read_non_empty("Employee ID     : ")
        employee = find_employee_by_id(employees, employee_id)
        matches = [employee] if employee is not None else []
    else:
        name = read_non_empty("Employee Name   : ").casefold()
        matches = [employee for employee in employees if employee["name"].casefold() == name]
    if not matches:
        print("No employee matched your search.")
        return
    print(f"Matches found: {len(matches)}")
    for employee in matches:
        display_employee(employee)


def calculate_employee_salary(employees):
    """Look up an employee and show the full annual salary breakdown."""
    print("\n--- CALCULATE SALARY ---")
    if not employees:
        print("No employees are available for salary calculation.")
        return
    employee_id = read_non_empty("Employee ID     : ")
    employee = find_employee_by_id(employees, employee_id)
    if employee is None:
        print("Employee ID not found.")
        return
    display_employee(employee)


def salary_analysis(employees):
    """Report all required workforce statistics using annual net salaries."""
    print("\n--- SALARY ANALYSIS ---")
    summary = summarize_salaries(employees)
    if summary is None:
        print("No employees are available for salary analysis.")
        return
    print("All figures use annual net salary in GBP.")
    print(f"Total Employees               : {summary['count']}")
    print(f"Highest Net Salary            : {format_money(summary['highest'])}")
    print(f"Highest Earner(s)              : {employee_labels(summary['highest_employees'])}")
    print(f"Lowest Net Salary             : {format_money(summary['lowest'])}")
    print(f"Lowest Earner(s)               : {employee_labels(summary['lowest_employees'])}")
    print(f"Average Net Salary            : {format_money(summary['average'])}")
    print(f"Earning more than £50,000      : {summary['above_50000']}")
    print(f"Earning less than £30,000      : {summary['below_30000']}")
    print(f"Total Annual Payroll Cost Net : {format_money(summary['total'])}")


def department_analysis(employees):
    """Filter a department without case differences, then analyse its net pay."""
    print("\n--- DEPARTMENT ANALYSIS ---")
    if not employees:
        print("No employees are available for department analysis.")
        return
    department = read_non_empty("Department      : ")
    selected = [employee for employee in employees
                if employee["department"].casefold() == department.casefold()]
    summary = summarize_salaries(selected)
    if summary is None:
        print(f"No employees found in department '{department}'.")
        return
    print(f"Department                    : {selected[0]['department']}")
    print("All figures use annual net salary in GBP.")
    print(f"Number of Employees           : {summary['count']}")
    print(f"Total Salary                  : {format_money(summary['total'])}")
    print(f"Average Salary                : {format_money(summary['average'])}")
    print(f"Highest Salary                : {format_money(summary['highest'])}")
    print(f"Highest Earner(s)              : {employee_labels(summary['highest_employees'])}")
    print(f"Lowest Salary                 : {format_money(summary['lowest'])}")
    print(f"Lowest Earner(s)               : {employee_labels(summary['lowest_employees'])}")


def update_employee(employees):
    """Update one permitted field and show the before and after salary details."""
    print("\n--- UPDATE EMPLOYEE ---")
    if not employees:
        print("No employees are available to update.")
        return
    employee_id = read_non_empty("Employee ID     : ")
    employee = find_employee_by_id(employees, employee_id)
    if employee is None:
        print("Employee ID not found. No record was updated.")
        return
    print("BEFORE UPDATE")
    display_employee(employee)
    print("1. Department\n2. Basic Salary\n3. Allowance\n4. Bonus\n5. Deduction\n6. Cancel")
    fields = {
        "1": ("department", "Department"),
        "2": ("basic_salary", "Basic Salary"),
        "3": ("allowance", "Allowance"),
        "4": ("bonus", "Bonus"),
        "5": ("deduction", "Deduction"),
    }
    while True:
        choice = input("Choose one field (1-6): ").strip()
        if choice == "6":
            print("Update cancelled. No details changed.")
            return
        if choice in fields:
            break
        print("Invalid choice. Enter a number from 1 to 6.")
    field, label = fields[choice]
    if field == "department":
        value = read_non_empty("New Department  : ")
    else:
        value = read_amount(f"New {label}")
    employee[field] = value
    print(f"Employee {employee['employee_id']} updated successfully.")
    print("AFTER UPDATE")
    display_employee(employee)


def delete_employee(employees):
    """Delete an existing employee only after an explicit YES confirmation."""
    print("\n--- DELETE EMPLOYEE ---")
    if not employees:
        print("No employees are available to delete.")
        return
    employee_id = read_non_empty("Employee ID     : ")
    employee = find_employee_by_id(employees, employee_id)
    if employee is None:
        print("Employee ID not found. No record was deleted.")
        return
    display_employee(employee)
    confirmation = input("Type YES to delete, or anything else to cancel: ").strip().casefold()
    if confirmation != "yes":
        print("Deletion cancelled. The employee is still stored.")
        return
    employees.remove(employee)
    print(f"Employee {employee['employee_id']} deleted successfully.")


def print_menu():
    """Show the eight modules and the single normal exit option."""
    print("\n" + "=" * 44)
    print("     EMPLOYEE SALARY MANAGEMENT SYSTEM")
    print("=" * 44)
    print("1. Add Employee")
    print("2. View All Employees")
    print("3. Search Employee")
    print("4. Calculate Salary")
    print("5. Salary Analysis")
    print("6. Department Analysis")
    print("7. Update Employee")
    print("8. Delete Employee")
    print("9. Exit")
    print("=" * 44)


def main():
    """Run the menu against one shared list until exit or interrupted input."""
    employees = load_seed_data()
    actions = {
        "1": add_employee,
        "2": view_all_employees,
        "3": search_employee,
        "4": calculate_employee_salary,
        "5": salary_analysis,
        "6": department_analysis,
        "7": update_employee,
        "8": delete_employee,
    }
    print("Project by Shweta Yadav | PGDA0526 | Python Phase 4 Level 2")
    print("10 starter employees loaded. All amounts are annual GBP.")
    print("Records are held in memory; changes are not saved after exit.")
    print("Net salary is gross less the supplied deduction, without PAYE or NI.")
    try:
        while True:
            print_menu()
            choice = input("Enter your choice (1-9): ").strip()
            if choice == "9":
                print("Session closed. Changes were held in memory and have not been saved.")
                break
            if choice in actions:
                actions[choice](employees)
            else:
                print("Invalid choice. Enter a number from 1 to 9.")
    except (EOFError, KeyboardInterrupt):
        print("\nInput ended. Session closed; changes have not been saved.")


if __name__ == "__main__":
    main()
