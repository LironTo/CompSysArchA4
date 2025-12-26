.data

enter: .asciiz "\n"
main_menu: .asciiz "Main Menu:\n1. Check Balance\n2. Deposit Money\n3. Withdraw Money\n4. Exit\n"
check_balance: .asciiz "Current Balance: $"
enter_money_dep: .asciiz "Enter deposit amount: "
enter_money_with: .asciiz "Enter withdrawal amount: "
good_bye: .asciiz "Thank you for using the ATM. Goodbye!"
err_five_k: .asciiz "Error: Deposit amount cannot exceed $5000\n"
err_no_money: .asciiz "Error: Insufficient funds or withdrawal limit exceeded\n"
err_input: .asciiz "Error: Input is not legal\n"
enter_pin: .asciiz "Enter PIN: "
inc_pin: .asciiz "Error: Incorrect PIN\n"
str_to_int: .space 128
no_more_tries: .asciiz "Error: No attempts remaining. Exiting program"



.text

main: # Creates first values and calls the password check function
li $s0, 1000 # Balance reg
li $s1, 1234 # PIN Code
li $t3, 3 # Number of tries
j pass_check # Starts the loop of 3 tries


pass_check: # Check password entered
li $v0, 4
la $a0, enter_pin
syscall
li $v0, 5 # Input password
syscall
move $t4, $v0
beq $t4, $s1, currentStat # If password was correct
li $v0, 4
la $a0, inc_pin
syscall
subi $t3, $t3, 1
bgt $t3, 0, pass_check # If there's tries, go back to the top of the loop
li $v0, 4
la $a0, no_more_tries # Incorrect 3 times
syscall
li $v0, 10 # Closes the app
syscall


currentStat: # Main menu
li $v0, 4
la $a0, main_menu
syscall
li $v0, 5 # Input operation number
syscall
move $t0, $v0
beq $t0, 1, check_bal
beq $t0, 2, deposit_money
beq $t0, 3, withdraw_money
beq $t0, 4, exit


check_bal: # Check current money state
li $v0, 4
la $a0, check_balance
syscall
li $v0, 1
move $a0, $s0
syscall # Prints the amount of money in the balance at the moment
li $v0, 4
la $a0, enter
syscall
j currentStat # Returns to menu


deposit_money: # Deposit money to the bank
li $v0, 4
la $a0, enter_money_dep
syscall
li $v0, 8
la $a0, str_to_int
li $a1, 128
syscall
jal check_if_int # Sends to check if the string input is an integer
lw $t1, str_to_int # Gets the number if the string was a number
bgt $t1, 5000, error_greater_fivek # 5k deposit check
add $s0, $s0, $t1
j currentStat # Returns to main menu


error_greater_fivek: # Error: if deposit is greater than 5000
li $v0, 4
la $a0, err_five_k
syscall
j currentStat # Returns to main menu


withdraw_money: # Withdraw money from the bank
li $v0, 4
la $a0, enter_money_with
syscall
li $v0, 8
la $a0, str_to_int
li $a1, 128
syscall
jal check_if_int # Sends to check if the string input is an integer
lw $t2, str_to_int # Gets the number if the string was a number
blt $s0, $t2, error_ins_funds_lim # Check if there is enough money in balance
bgt $t2, 500, error_ins_funds_lim # Check if no more the 500 withdraw
sub $s0, $s0, $t2
j currentStat # Returns to main menu

error_ins_funds_lim: # Error: Not enough money in balance or over 500$ to withdraw.
li $v0, 4
la $a0, err_no_money
syscall
j currentStat # Returns to main menu

check_if_int: # Checks if the string got from the user can be integer
li $t7, 0 # Counter for the loop
li $t5, 0 # The number from the string
j check_if_int_loop

check_if_int_loop: # Loop on the string to check if its a number
beq $t7, 128, back_to_func # If the loop reached its max length, Send to function that returns to the original
lb $a0, str_to_int($t7)
li $t6, '\n'
beq $a0, $t6, back_to_func # String ends with '\n', Send to function that returns to the original
li $t6, '0'
blt $a0, $t6, error_input # Stop if it not in the range between 0 to 9
li $t6, '9'
blt $t6, $a0, error_input
andi $a0, $a0, 0x0F # cast to int
li $t6, 10
mult $t5, $t6 # Each time multiply by 10 
mflo $t5 
add $t5, $t5, $a0 # Adds to the digits number
addi $t7, $t7, 1 # Counter++
j check_if_int_loop # Back to the top of the loop

back_to_func:
la $a0, str_to_int
sw $t5, 0($a0) # Save the sum to the global variable
jr $ra # Jumps back to the original


error_input: # Error: got illegal input
li $v0, 4
la $a0, err_input
syscall
j currentStat # Returns to main menu


exit: # Ends the program
li $v0, 4
la $a0, good_bye
syscall
li $v0, 10
syscall
