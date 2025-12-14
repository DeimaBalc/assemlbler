################################################################################
# RISC-V Assembly Program for RARS
# Student: Deimantė Balčiūtė
# Course: BioInf, Year 2
# 
# Purpose: 
#   Count numbers in the 4th column of a CSV file that contain ONLY the 
#   digits {0, 6, 9}.  Numbers with any other digits are excluded.
#
# Input:  input. csv  - CSV file with semicolon (;) delimiters
# Output: output. txt - Contains the count of valid numbers
#
# Algorithm:
#   1. Print student information to console
#   2. Open and read the entire input. csv file into memory
#   3. Skip the header row
#   4. For each data row:
#      a. Count semicolons to find the 4th column
#      b. Validate that the number contains only digits 0, 6, or 9
#      c.  Increment counter if valid
#   5. Convert the count to a string and write to output.txt


#TO DO
#Reikia atidaryti faila ir ji skaityti dalimis, pakeisti open_and_procces_file visur kitur kaip ir gerai.
################################################################################

.data

#---Personal_Info---
name:   .asciz "Vardas:  Deimantė Balčiūtė\n"
course: .asciz "Programa: BioInf\n"
group:  .asciz "Kursas: 2\n"

#---FileNames_and_Buffers---
input_filename:   .asciz "input.csv"
output_filename:  .asciz "output.txt"
read_buffer:       .space 4096  # Buffer to hold entire file content
result_buffer:    .space 12    # Buffer to hold the final count as a string

#---Strings_and_Constants---
newline:           .asciz "\n"

#---Error_Messages---
err_open_in:       .asciz "Error: Could not open input file 'input.csv'\n"
err_open_out:     .asciz "Error: Could not create output file 'output.txt'\n"
err_read:         .asciz "Error: Could not read input file\n"

################################################################################
# Register Usage Convention (Saved Registers):
#   s0: Input file descriptor (only used during file operations)
#   s1: Output file descriptor (kept open throughout program)
#   s2: Total bytes read from input file
#   s3: Current read position pointer in read_buffer
#   s4: End of buffer pointer (read_buffer + s2)
#   s5: Count of valid numbers found in 4th column
#   s6: Flag to check if header has been skipped (0=no, 1=yes)
# Temporary Registers (used within functions):
#   t0-t5: General temporary values, loop counters, character comparisons
#   a0-a2: Function arguments and return values
#   ra:     Return address for function calls
################################################################################

.text
.global _start

################################################################################
# Main Program Entry Point
################################################################################
_start: 
    # Display student information to console
    jal ra, print_personal_info
    
    # Open input file, create output file, and read all data into buffer
    jal ra, open_and_process_files
   
    # Convert the count (in s5) to a string for output
    mv  a0, s5              # a0 = integer count to convert
    la  a1, result_buffer   # a1 = destination buffer
    jal ra, int_to_string   # Returns:  a0 = string length
    
    # Write the count string to output.txt
    li  a7, 64              # Syscall 64: write to file
    mv  a2, a0              # a2 = number of bytes to write (string length)
    mv  a0, s1              # a0 = file descriptor (output file)
    la  a1, result_buffer   # a1 = buffer address containing the string
    ecall
    
    li a7, 4
    la a0, result_buffer
    ecall
    
    # Clean up and exit
    j close_output_and_exit

################################################################################
# Function: int_to_string
# Purpose:  Converts a non-negative integer to a null-terminated ASCII string
#
# Parameters:
#   a0 - The integer to convert
#   a1 - Address of buffer to store the resulting string
#
# Returns: 
#   a0 - Length of the string (excluding null terminator)
#
# Algorithm:
#   1. Extract digits by repeatedly dividing by 10 (stores in reverse)
#   2. Reverse the digits to get correct order
#
# Register Usage: 
#   t0 - Working copy of the number
#   t1 - Current buffer position pointer
#   t2 - Divisor (10) / start pointer during reversal
#   t3 - Current digit / end pointer during reversal
#   t4, t5 - Characters being swapped during reversal
################################################################################
int_to_string: 
    mv   t0, a0                     # t0 = number to convert
    mv   t1, a1                     # t1 = buffer pointer
    li   t2, 10                     # t2 = divisor (10)
    beq  t0, zero, .is_zero         # Special case:  if number is 0
    
.conversion_loop:
    beq  t0, zero, .reverse_loop_start  # When no digits left, start reversing
    rem  t3, t0, t2                 # t3 = current digit (n % 10)
    div  t0, t0, t2                 # t0 = remaining number (n / 10)
    addi t3, t3, '0'                # Convert digit to ASCII ('0' = 48)
    sb   t3, 0(t1)                  # Store ASCII character in buffer
    addi t1, t1, 1                  # Move buffer pointer forward
    j    .conversion_loop           # Continue with next digit
    
.is_zero:
    li   t3, '0'                    # ASCII for '0'
    sb   t3, 0(t1)                  # Store '0' in buffer
    addi t1, t1, 1                  # Advance pointer
    j    .reverse_loop_start        # Go to reversal
    
.reverse_loop_start:
    sb   zero, 0(t1)                # Null-terminate the string
    sub  t1, t1, a1                 # t1 = length of string
    mv   a0, t1                     # Store length in a0 for return value
    mv   t2, a1                     # t2 = pointer to start of string
    add  t3, a1, t1                 # t3 = pointer past end of string
    addi t3, t3, -1                 # t3 = pointer to last character
    
.reverse_loop:
    blt  t3, t2, .done_reverse      # If end <= start, reversal complete
    lb   t4, 0(t2)                  # Load character from start
    lb   t5, 0(t3)                  # Load character from end
    sb   t5, 0(t2)                  # Store end character at start
    sb   t4, 0(t3)                  # Store start character at end
    addi t2, t2, 1                  # Move start pointer right
    addi t3, t3, -1                 # Move end pointer left
    j    .reverse_loop              # Continue swapping
    
.done_reverse:
    ret                             # Return to caller

################################################################################
# Function: print_personal_info
# Purpose:  Displays student name, program, and course information to console
#
# Uses:  Syscall 4 (print string)
################################################################################
print_personal_info:
    li   a7, 4                      # Syscall 4: print string
    la   a0, name                   # Load address of name string
    ecall                           # Print name
    
    la   a0, course                 # Load address of course string
    ecall                           # Print course
    
    la   a0, group                  # Load address of group string
    ecall                           # Print group
    
    ret                             # Return to caller

################################################################################
# Function: open_and_read_files
# Purpose: Opens input. csv for reading, output.txt for writing, reads entire
#          input file into memory, then closes input file
#
# Side Effects:
#   s0 - Input file descriptor (temporarily, closed before return)
#   s1 - Output file descriptor (remains open)
#   s2 - Number of bytes read from input file
#
# Error Handling:  Jumps to appropriate error handlers if operations fail
################################################################################
open_and_process_files:  

    addi sp, sp, -4
    sw   ra, 0(sp)
    
    # Open input.  csv for reading
    li   a7, 1024                   
    la   a0, input_filename         
    li   a1, 0                      
    ecall                           
    blt  a0, zero, error_open_in    # If a0 < 0, opening failed
    mv   s0, a0                     # Save valid file descriptor
    
    # Open/create output.txt for writing
    li   a7, 1024                   
    la   a0, output_filename        
    li   a1, 1                      
    ecall                           
    blt  a0, zero, error_open_out   
    mv   s1, a0                     
    
    # Initialize counters
    li   s5, 0                      
    li   s6, 0                      

read_loop:   
    # Read a chunk from the input file
    li   a7, 63                     
    mv   a0, s0                     # Use file descriptor from s0
    la   a1, read_buffer            
    li   a2, 4096                   
    ecall                           
    
    # Check results IMMEDIATELY
    blt  a0, zero, error_read       # Negative = error
    beq  a0, zero, read_done        # Zero = EOF, we're done
    
    # Only if we got data (a0 > 0) do we process
    mv   s2, a0                     # Save byte count
    
    # Find the last complete line in buffer
    la   t0, read_buffer            # t0 = start of buffer
    add  t1, t0, s2                 # t1 = end of buffer
    addi t1, t1, -1                 # t1 = last byte position
    
.find_last_newline:
    blt  t1, t0, .no_newline_found  # If we've checked entire buffer
    lb   t2, 0(t1)                  # Load character
    li   t3, '\n'
    beq  t2, t3, .newline_found     # Found newline
    addi t1, t1, -1                 # Move backwards
    j    .find_last_newline
    
.newline_found:
    # t1 points to the last newline
    addi t1, t1, 1                  # Move past the newline
    sub  s2, t1, t0                 # s2 = bytes up to and including last complete line
    
    # Calculate how many bytes to seek back
    la   t0, read_buffer
    add  t0, t0, a0                 # t0 = original end of read
    sub  t2, t0, t1                 # t2 = bytes to seek back
    
    # Seek backwards to position after last complete line
    beqz t2, .process_chunk         # If no partial line, skip seek
    li   a7, 62                     # Syscall 62: lseek
    mv   a0, s0                     # File descriptor
    sub  a1, zero, t2               # Negative offset (seek backwards)
    li   a2, 1                      # SEEK_CUR (from current position)
    ecall
    
.process_chunk:
    jal  ra, process_buffer         # Process the chunk
    j    read_loop                  # Go read next chunk

.no_newline_found: 
    # Entire buffer has no newline - process what we have
    jal  ra, process_buffer
    j    read_loop

read_done:
    # We reach here ONLY when read returns 0 (EOF)
    # Close the file
    li   a7, 57                     
    mv   a0, s0                     
    ecall
    
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret
################################################################################
# Function: process_buffer
# Purpose: Parse CSV data in read_buffer, count valid numbers in 4th column
#
# A valid number contains ONLY the digits 0, 6, and 9.
# Empty fields or numbers with other digits are invalid.
#
# Algorithm:
#   1. Skip header line (read until first newline)
#   2. For each data line:
#      - Count semicolons to locate the 4th column
#      - Validate the number in that column
#      - Skip to end of line and continue
#
# Side Effects:
#   s3 - Advanced through buffer during parsing
#   s5 - Incremented for each valid number found
#
# Register Usage Within Function:
#   t0 - Current character being examined
#   t1 - Column counter (0-based, so 3 = 4th column)
#   t2 - Character to compare against
################################################################################
process_buffer:
    # Prologue:  Save return address on stack
    addi sp, sp, -4                 # Allocate 4 bytes on stack
    sw   ra, 0(sp)                  # Save return address
    
    # Initialize buffer pointers and counter
    la   s3, read_buffer            # s3 = current position in buffer
    add  s4, s3, s2                 # s4 = end of buffer (start + bytes read)
    
################################################################################
# Skip Header Line
# Read characters until we encounter the first newline (\n)
################################################################################
    beqz s6, .skip_header
    j parse_line_start
    
.skip_header:
skip_header_loop:
    bge  s3, s4, done               # If reached end of buffer, exit
    lb   t0, 0(s3)                  # Load current character
    addi s3, s3, 1                  # Move to next character
    li   t2, '\n'                   # Compare against newline
    bne  t0, t2, skip_header_loop   # If not newline, continue skipping
    # Header skipped, fall through to parse data lines
    li s6, 1

################################################################################
# Parse Data Lines
# For each line, count semicolons to find the 4th column
################################################################################
parse_line_start:
    li   t1, 0                      # t1 = column counter (0-based)

parse_char_loop:
    bge  s3, s4, done               # If reached end of buffer, exit
    lb   t0, 0(s3)                  # Load current character
    addi s3, s3, 1                  # Move to next character
    
    # Check if we reached end of line
    li   t2, '\n'                   # Compare against newline
    beq  t0, t2, parse_line_start   # If newline, start parsing next line
    li   t2, '\r'                   # Compare against carriage return
    beq  t0, t2, parse_line_start   # If CR, start parsing next line
    
    # Check if current character is a column delimiter
    li   t2, ';'                    # Compare against semicolon
    bne  t0, t2, parse_char_loop    # If not semicolon, continue in same column
    
    # Found a semicolon - we've crossed into the next column
    addi t1, t1, 1                  # Increment column counter
    li   t2, 3                      # Check if we're at column 3 (0-based)
    beq  t1, t2, found_4_columb     # If yes, process the 4th column
    j    parse_char_loop            # Otherwise, continue parsing

################################################################################
# Process 4th Column
# s3 now points to the first character of the 4th column value
################################################################################
found_4_columb:
    jal  ra, check_4_column         # Validate the number
    # After return, s3 points past the delimiter
    
    # Check if we're already at end of buffer
    bge  s3, s4, done               # If at EOF, exit
    
    # Check what delimiter we just passed
    lb   t0, -1(s3)                 # Load the delimiter
    li   t1, '\n'                   # Compare against newline
    beq  t0, t1, parse_line_start   # If newline, start next line
    li   t1, '\r'                   # Compare against carriage return
    beq  t0, t1, parse_line_start   # If CR, start next line
    
    # Otherwise, skip remaining columns on this line
    j    skip_to_eol
################################################################################
# Skip to End of Line
# Continue reading characters until we find a newline
################################################################################
skip_to_eol:
    bge  s3, s4, done               # If reached end of buffer, exit
    lb   t0, 0(s3)                  # Load current character
    addi s3, s3, 1                  # Move to next character
    li   t2, '\n'                   # Compare against newline
    beq  t0, t2, parse_line_start   # If newline, go parse next line
    li   t2, '\r'                   # Compare against carriage return
    bne  t0, t2, skip_to_eol        # If not CR, keep skipping
    j    parse_line_start           # If CR found, start next linene

################################################################################
# Function: check_4_column
# Purpose: Validate that the current field contains only digits {0, 6, 9}
#
# Entry Conditions:
#   s3 - Points to first character of the field to validate
#
# Exit Conditions:
#   s3 - Points past the validated field (at ';', '\n', or EOF)
#   s5 - Incremented if field is valid
#
# Validation Rules:
#   - Empty fields are INVALID
#   - Fields must contain at least one digit
#   - ALL digits must be from the set {0, 6, 9}
#   - Any other character makes the field INVALID
################################################################################
check_4_column: 
    # Check for empty field
    bge  s3, s4, number_is_invalid  # EOF means empty field
    lb   t0, 0(s3)                  # Load first character
    
    li   t1, ';'                    # Check if field starts with delimiter
    beq  t0, t1, number_is_invalid  # Empty field (;;) is invalid
    li   t1, '\n'                   # Check if field starts with newline
    beq  t0, t1, number_is_invalid  # Empty field at line end is invali
    li   t1, '\r'                   # Compare against carriage return
    beq  t0, t1, number_is_invalid   # If CR, start next line immediately
    
################################################################################
# Validate Each Digit
# Check every character until we reach a delimiter, newline, or EOF
################################################################################
check_digit_loop:
    bge  s3, s4, number_is_valid    # If EOF reached while valid, accept it
    lb   t0, 0(s3)                  # Load current character
    
    # Check for field/line terminators (valid end points)
    li   t2, ';'                    # Check for column delimiter
    beq  t0, t2, number_is_valid    # End of field, number is valid
    
    li   t2, '\n'                   # Check for line terminator
    beq  t0, t2, number_is_valid    # End of line, number is vali
    li   t1, '\r'                   # Compare against carriage return
    beq  t0, t1, number_is_valid   # If CR, start next line immediately
    
    # Check if current character is an allowed digit
    li t2, '-'
    beq t0, t2, continue_checking
    
    li   t2, '0'                    # Check for digit '0'
    beq  t0, t2, continue_checking  # Valid digit, continue
    
    li   t2, '6'                    # Check for digit '6'
    beq  t0, t2, continue_checking  # Valid digit, continue
    
    li   t2, '9'                    # Check for digit '9'
    beq  t0, t2, continue_checking  # Valid digit, continue
    
    # Current character is not 0, 6, or 9
    j    number_is_invalid          # Number contains invalid digit

continue_checking:
    addi s3, s3, 1                  # Move to next character
    j    check_digit_loop           # Continue validation

number_is_valid:
    addi s3, s3, 1                  # ove past the delimiter
    addi s5, s5, 1                  # Increment valid number counter
    li a7, 1
    li a0, 0
    add a0, a0, s5
    ecall
    
    li a7, 4
    la   a0, newline
    ecall
    
    ret                             # Return to caller
number_is_invalid:
.skip_invalid_field:
    bge  s3, s4, invalid_done       # If chunk ends, we're done skipping
    lb   t0, 0(s3)
    addi s3, s3, 1                  # Move to next character
    li   t2, ';'
    beq  t0, t2, invalid_done
    li   t2, '\n'
    beq  t0, t2, invalid_done
    li   t2, '\r'
    beq  t0, t2, invalid_done
    j    .skip_invalid_field
invalid_done:
    ret                             # Return to main parser loop
    
################################################################################
# Exit Point for process_buffer
################################################################################
done:
    # Epilogue: Restore return address from stack
    lw   ra, 0(sp)                  # Restore return address
    addi sp, sp, 4                  # Deallocate stack space
    ret                             # Return to caller

################################################################################
# Unused Helper Function:  eol
# Purpose: Skip to end of current line (not currently used in main logic)
################################################################################
eol: 
.find_loop:
    bge  s3, s4, .find_exit         # If reached end of buffer, exit
    lb   t0, 0(s3)                  # Load current character
    addi s3, s3, 1                  # Move to next character
    li   t2, '\n'                   # Compare against newline
    beq  t0, t2, .find_exit
    li   t2, '\r'                   # Compare against carriage return
    bne  t0, t2, .find_loop         # If not CR, continue searching
.find_exit:
    ret                             # Return to caller

################################################################################
# Error Handlers
# Display error message and exit with failure code
################################################################################
error_open_in:
    li   a7, 4                      # Syscall 4: print string
    la   a0, err_open_in            # Load error message
    ecall                           # Print to console
    j    exit_fail                  # Exit with error code

error_open_out: 
    li   a7, 4                      # Syscall 4: print string
    la   a0, err_open_out           # Load error message
    ecall                           # Print to console
    j    exit_fail                  # Exit with error code

error_read:
    li   a7, 4                      # Syscall 4: print string
    la   a0, err_read               # Load error message
    ecall                           # Print to console
    j    exit_fail                  # Exit with error code

################################################################################
# Clean Exit Procedures
################################################################################
close_output_and_exit:
    # Close output file
    li   a7, 57                     # Syscall 57: close file
    mv   a0, s1                     # a0 = output file descriptor
    ecall                           # Close the file
    
    j    exit_success               # Exit with success code

exit_success:
    li   a7, 10                     # Syscall 10: exit program
    ecall                           # Exit with code 0 (success)

exit_fail:
    li   a7, 93                     # Syscall 93: exit with code
    li   a0, 1                      # a0 = exit code (1 = failure)
    ecall                           # Exit program

################################################################################
# End of Program
################################################################################