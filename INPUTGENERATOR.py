import random


def generate_valid_number():
    """Generate a number containing only digits 0, 6, 9"""
    length = random.randint(1, 6)
    digits = ['0', '6', '9']
    number = ''.join(random.choice(digits) for _ in range(length))
    # Occasionally make it negative
    if random.random() < 0.2:
        number = '-' + number
    return number


def generate_invalid_number():
    """Generate a number containing at least one digit that's not 0, 6, or 9"""
    length = random.randint(1, 6)
    # Include at least one invalid digit
    invalid_digits = ['1', '2', '3', '4', '5', '7', '8']
    all_digits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']

    number = str(random.randint(1, 999999))
    # Make sure it contains at least one non-0,6,9 digit
    if all(d in ['0', '6', '9', '-'] for d in number):
        # Force an invalid digit
        pos = random.randint(0, len(number) - 1)
        number = number[:pos] + random.choice(invalid_digits) + number[pos + 1:]

    return number


def generate_row(row_num):
    """Generate a single CSV row with 6 columns"""
    col1 = f"ID{row_num: 04d}"
    col2 = random.choice(["TypeA", "TypeB", "TypeC", "TypeD"])
    col3 = random.randint(100, 9999)

    # Column 4 - the one we're validating
    # 40% valid, 40% invalid, 10% empty, 10% edge cases
    rand = random.random()
    if rand < 0.4:
        col4 = generate_valid_number()
    elif rand < 0.8:
        col4 = generate_invalid_number()
    elif rand < 0.9:
        col4 = ""  # Empty field
    else:
        # Edge cases
        edge_cases = ["0", "6", "9", "00", "66", "99", "069", "960", "-0", "-6", "-9", "-696"]
        col4 = random.choice(edge_cases)

    col5 = round(random.uniform(10.0, 999.9), 2)
    col6 = random.choice(["Active", "Inactive", "Pending", "Complete"])

    return f"{col1};{col2};{col3};{col4};{col5};{col6}"


def main():
    filename = "input.csv"

    with open(filename, 'w') as f:
        # Write header
        f.write("ID;Type;Value;SpecialNumber;Score;Status\n")

        # Write 1000 data rows
        for i in range(1, 1001):
            row = generate_row(i)
            f.write(row + "\n")

    print(f"Generated {filename} with 1000 rows of test data")

    # Print some statistics
    with open(filename, 'r') as f:
        lines = f.readlines()[1:]  # Skip header

    valid_count = 0
    invalid_count = 0
    empty_count = 0

    for line in lines:
        parts = line.strip().split(';')
        if len(parts) >= 4:
            col4 = parts[3]
            if col4 == "":
                empty_count += 1
            else:
                # Check if valid (only contains 0, 6, 9, and optionally -)
                is_valid = all(c in '069-' for c in col4) and col4 != '-'
                if is_valid:
                    valid_count += 1
                else:
                    invalid_count += 1

    print(f"\nStatistics:")
    print(f"  Valid numbers (only 0, 6, 9): {valid_count}")
    print(f"  Invalid numbers:  {invalid_count}")
    print(f"  Empty fields: {empty_count}")
    print(f"  Total:  {valid_count + invalid_count + empty_count}")
    print(f"\nExpected output in output.txt:  {valid_count}")


if __name__ == "__main__":
    main()