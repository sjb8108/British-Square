# FILE:         $BritishSquare.asm$
# AUTHOR:       Scott Bullock
#
# DESCRIPTION:
#	Simulates two users playing the game British Square Game
#

#
# CONSTANT DECLARATIONS
#
PRINT_INT	= 1		    # code for syscall to print integer
PRINT_STRING	= 4		# code for syscall to print a string
READ_INT	= 5		    # code for syscall to read an int
TEN = 10            #Used to determine if we need two or one space bars
FIVE = 5            #Used to see if we are at the left or right side of boards
FOUR = 4            #used for displacement indexing
TERMINATE = 15    #Used to see if we are done printing the board
OAsciiValue = 79    #Used to determine if we print X
XAsciiValue = 88    #used to determine if we print O
QUIT = -2
SKIP = -1
MIDDLESQUARE = 12
MAXMOVE = 24
ONE = 1
TWENTYFIVE = 25
TWO = 2
#
# DATA DECLARATIONS
#
        .data
#Game messages/data values
intro_msg:
        .ascii  "\n****************************\n"
	      .ascii	"**     British Square     **\n"
	      .asciiz "****************************\n"
gameTotal:
        .asciiz "Game Totals"
#Player messages/data values
playerONoMoves:
        .asciiz "Player O has no legal moves, turn skipped.\n"
playerXNoMoves:
        .asciiz "Player X has no legal moves, turn skipped.\n"
playerXMove:
        .asciiz "Player X enter a move (-2 to quit, -1 to skip move): \n"
playerOMove:
        .asciiz "Player O enter a move (-2 to quit, -1 to skip move): \n"
illegalMove:
        .ascii  "Illegal move, can't place first " 
        .asciiz "stone of game in middle square\n"
illegalLocation:
        .asciiz "Illegal location, try again\n"
spaceNotOpen:
        .asciiz "Illegal move, square is occupied\n"
spaceBlocked:
        .asciiz "Illegal move, square is blocked\n"
playerOQuit:
        .asciiz "Player O quit the game.\n"
playerXQuit:
        .asciiz "Player X quit the game.\n"
playerOTotal:
        .asciiz  "O's total="
playerXTotal:
        .asciiz  "X's total="
playerOWins:
        .ascii   "************************\n"
        .ascii   "**   Player O wins!   **\n"
        .asciiz  "************************\n"
playerXWins:
        .ascii   "************************\n"
        .ascii   "**   Player X wins!   **\n"
        .asciiz  "************************\n"
playerTie:
        .ascii   "************************\n"
        .ascii   "**   Game is a tie    **\n"
        .asciiz  "************************\n"
#Board commands/data values
board_numbers:
        .word   0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
        .word   11, 12, 13, 14, 15, 16, 17, 18, 19
        .word   20, 21, 22, 23, 24
topOrBottomBoard:
        .asciiz "***********************\n"
betweenRowsOnBoard:
        .asciiz "*+---+---+---+---+---+*\n"
oneSpacebar:
        .asciiz  " "
twoSpacebar:
        .asciiz  "  "
threeSpacebar:
        .asciiz  "   "
threeX:
        .asciiz  "XXX"
threeO:
        .asciiz  "OOO"
leftSideBoard:
        .asciiz  "*|"
rightSideBoard:
        .asciiz  "*\n"
splitLine:
        .asciiz  "|"
#Other/Misc commands/data values
newline:
	      .asciiz  "\n"
buffer: 
        .space   4
#
# MAIN PROGRAM
#
        .text
	      .align  2
        .globl	main
        
main:
        addi    $sp, $sp, -4
        sw      $ra, 0($sp)
        la      $a0, intro_msg
        li      $v0, PRINT_STRING
        syscall                  
        #Prints welcome msg
        la      $a0, newline
        syscall
        la      $a0, board_numbers
        jal     PrintBoard       
        #Prints the initial board
        la      $a0, board_numbers
        jal     PlayGame         
        #Does the while loop of playing the game
        lw      $ra, 0($sp)
        addi    $sp, $sp, 4
        jr      $ra

#
# Name:         PrintBoard
# Description:  Prints the current state of the board
#
# Arguments:    a0: the pointer to the first value in the board

# Returns:      None
         
PrintBoard:
        #Storing registers
        addi    $sp, $sp, -52  
        sw      $ra, 48($sp)
        sw      $a3, 44($sp)
        sw      $a2, 40($sp)
        sw      $a1, 36($sp)
        sw      $a0, 32($sp)
        sw      $s7, 28($sp)
        sw      $s6, 24($sp)
        sw      $s5, 20($sp)
        sw      $s4, 16($sp)
        sw      $s3, 12($sp)
        sw      $s2, 8($sp)
        sw      $s1, 4($sp)
        sw      $s0, 0($sp)
        
        move    $s0, $zero     
        #s0 will be used to keep track of what row we are on
        move    $s1, $zero     
        #s1 = 0 if we are at top of block, 1 if at below of block
        move    $s2, $zero     
        #Keep track of what part of the row we are at
        move    $s3, $zero     
        #keep track what block/index we are at in the board
        move    $s4, $a0       
        #s4 will be the board
        
        la      $a0, topOrBottomBoard     
        li      $v0, PRINT_STRING
        syscall
        la      $a0, betweenRowsOnBoard
        syscall
        #prints the first two lines of the board
        
PrintRowsLoop:
        #Checks if we are at the end of the printing process
        li      $t0, TERMINATE
        beq     $s0, $t0, ExitPrintRowsLoop    
        la      $a0, leftSideBoard
        li      $v0, PRINT_STRING
        syscall
        #Sees if we on the top or bottom of a row
        beq     $s1, $zero, PrintTopOfRow      
        j       PrintBottomOfRow
ReturnFromPrintingRow:
        la      $a0, rightSideBoard
        li      $v0, PRINT_STRING
        syscall
        beq     $s1, $zero, switchFromTopToBottom
        j       switchFromBottomToTop

switchFromTopToBottom:
        addi    $s0, $s0, 1     
        #Goes next row
        move    $s2, $zero      
        #resets to beginning of the row
        addi    $s1, $s1, 1
        addi    $s3, $s3, -5
        j       PrintRowsLoop
        
switchFromBottomToTop:
        addi    $s0, $s0, 2     
        #Goes next row twice
        move    $s2, $zero      
        #resets to beginning of the row
        addi    $s1, $s1, -1
        la      $a0, betweenRowsOnBoard
        li      $v0, PRINT_STRING
        syscall
        j       PrintRowsLoop


PrintTopOfRow:
        li      $t0, FIVE
        slt     $t1, $s2, $t0                  
        #sees if s2 < 5
        beq     $t1, $zero, ReturnFromPrintingRow  
        #ends loop if s2 >= 5
        
        li      $t0, FOUR
        mul     $t1, $t0, $s3
        add     $t2, $t1, $s4
        lw      $t3, 0($t2)                     
        #Loads the current block in t3
        li      $t0, OAsciiValue
        beq     $t3, $t0, PrintThreeOTop
        li      $t0, XAsciiValue
        beq     $t3, $t0, PrintThreeXTop
        j       PrintThreeSpaces

PrintThreeOTop:
        la      $a0, threeO
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintTopOfRow

PrintThreeXTop:
        la      $a0, threeX
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintTopOfRow

PrintThreeSpaces:
        la      $a0, threeSpacebar
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintTopOfRow


PrintBottomOfRow:
        li      $t0, FIVE
        slt     $t1, $s2, $t0                  
        #sees if s2 < 5
        beq     $t1, $zero, ReturnFromPrintingRow  
        #ends loop if s2 >= 5
        
        li      $t0, FOUR
        mul     $t1, $t0, $s3
        add     $t2, $t1, $s4
        lw      $t3, 0($t2)                     
        #Loads the current block in t3
        li      $t0, OAsciiValue
        beq     $t3, $t0, PrintThreeOBottom
        li      $t0, XAsciiValue
        beq     $t3, $t0, PrintThreeXBottom
        #we know its a index number here
        li      $t0, TEN
        slt     $t1, $t3, $t0          
        #does t3 < 10? true if do two space, false its two digits and one space
        beq     $t1, $zero, PrintTwoDigitOneSpace
        j       PrintOneDigitTwoSpace

PrintThreeOBottom:
        la      $a0, threeO
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintBottomOfRow

PrintThreeXBottom:
        la      $a0, threeX
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintBottomOfRow

PrintTwoDigitOneSpace:
        move    $a0, $t3
        li      $v0, PRINT_INT
        syscall
        la      $a0, oneSpacebar
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintBottomOfRow

PrintOneDigitTwoSpace:
        move    $a0, $t3
        li      $v0, PRINT_INT
        syscall
        la      $a0, twoSpacebar
        li      $v0, PRINT_STRING
        syscall
        la      $a0, splitLine
        syscall
        addi    $s3, $s3, 1
        addi    $s2, $s2, 1
        j       PrintBottomOfRow


ExitPrintRowsLoop:
        la      $a0, topOrBottomBoard
        li      $v0, PRINT_STRING
        syscall
        la      $a0, newline
        syscall
        #Restoring all registers back
        lw      $ra, 48($sp)   
        lw      $a3, 44($sp)
        lw      $a2, 40($sp)
        lw      $a1, 36($sp)
        lw      $a0, 32($sp)
        lw      $s7, 28($sp)
        lw      $s6, 24($sp)
        lw      $s5, 20($sp)
        lw      $s4, 16($sp)
        lw      $s3, 12($sp)
        lw      $s2, 8($sp)
        lw      $s1, 4($sp)
        lw      $s0, 0($sp)
        addi    $sp, $sp, 52
        jr      $ra
                
#
# Name:         PlayGame
# Description:  Plays the game of British square game
#
# Arguments:    a0: the pointer to the first value in the board

# Returns:      None       
         
PlayGame:
        #Storing registers
        addi    $sp, $sp, -52  
        sw      $ra, 48($sp)
        sw      $a3, 44($sp)
        sw      $a2, 40($sp)
        sw      $a1, 36($sp)
        sw      $a0, 32($sp)
        sw      $s7, 28($sp)
        sw      $s6, 24($sp)
        sw      $s5, 20($sp)
        sw      $s4, 16($sp)
        sw      $s3, 12($sp)
        sw      $s2, 8($sp)
        sw      $s1, 4($sp)
        sw      $s0, 0($sp)
        
        move    $s0, $zero    
        #s0 will keep track how many points player O has
        move    $s1, $zero    
        #s1 will keep track how many points player X has
        addi    $s2, $s2, 1   
        #s2 is a boolean value to see if player O can play
        addi    $s3, $s3, 1   
        #s3 is a boolean value to see if player X can play
        move    $s4, $zero    
        #s4 will be a boolean to determine if its the first turn or not
        move    $s5, $zero    
        #s5 will have the players turn
        la      $s6, board_numbers 
        #s6 will be the board
        li      $s7, TWO      
        #s7 is to see if anyone quit at the end of the game
        
        
InGame:
        la      $a0, board_numbers
        li      $a1, XAsciiValue
        li      $a2, OAsciiValue
        jal     CheckIfPlayerCanPlay   
        #Checks if player X can play
        move    $s3, $v0               
        la      $a0, board_numbers
        li      $a1, OAsciiValue
        li      $a2, XAsciiValue
        jal     CheckIfPlayerCanPlay   
        #Checks if player O can play
        move    $s2, $v0
        beq     $s2, $s3, IsTheGameOverX
        j       PlayerXTurn
        
PlayerXTurn:
        beq     $s3, $zero, PlayerXCantMove
        la      $a0, playerXMove       
        #Sets up all arugments and printing to get player X move
        li      $v0, FOUR
        syscall
        li      $v0, FIVE
        syscall
        move    $s5, $v0               
        #puts the player turn into s5
        li      $t1, QUIT
        beq     $s5, $t1, PlayerXQuit   
        li      $t1, SKIP
        beq     $s5, $t1, PlayerXSkip
        li      $t1, 0
        beq     $s4, $t1, FirstPlayerFirstTurnCheck
        #Checks for quit or skip or middle square if good goes to next part
        
CheckMiddleStartDone:
        li      $t0, QUIT
        slt     $t8, $s5, $t0
        li      $t0, MAXMOVE
        slt     $t9, $t0, $s5
        bne     $t8, $t9, MoveOutOfBoundsX
        
        #at this point we know the move its on the board and not 12 first turn
        la      $a0, board_numbers
        move    $a1, $s5
        li      $a2, XAsciiValue
        li      $a3, ONE
        jal     IsValidMove   
        move    $t0, $v0       
        #t0 holds the boolean to determine if the move was valid or not
        beq     $t0, $zero, PlayerXTurn
        #put value in board
        
        li      $t0, FOUR
        mul     $t1, $t0, $s5
        add     $t2, $t1, $s6
        li      $t0, XAsciiValue
        sw      $t0, 0($t2)
        la      $a0, board_numbers
        jal     PrintBoard
        addi    $s1, $s1, 1
        addi    $s4, $s4, 1
        j       PlayerOTurn

PlayerOTurn:
        addi    $s4, $s4, 1
        la      $a0, board_numbers
        li      $a1, XAsciiValue
        li      $a2, OAsciiValue
        jal     CheckIfPlayerCanPlay   
        #Checks if player X can play
        move    $s3, $v0               
        la      $a0, board_numbers
        li      $a1, OAsciiValue
        li      $a2, XAsciiValue
        jal     CheckIfPlayerCanPlay   
        #Checks if player O can play
        move    $s2, $v0
        beq     $s2, $s3, IsTheGameOverO
        
ContinueGame:
        beq     $s2, $zero, PlayerOCantMove
        la      $a0, playerOMove       
        #Sets up all arugments and printing to get player X move
        li      $v0, FOUR
        syscall
        li      $v0, FIVE
        syscall
        move    $s5, $v0               
        #puts the player turn into s5
        li      $t1, QUIT
        beq     $s5, $t1, PlayerOQuit  
        li      $t1, SKIP
        beq     $s5, $t1, PlayerOSkip
        li      $t0, QUIT
        slt     $t8, $s5, $t0
        li      $t0, MAXMOVE
        slt     $t9, $t0, $s5
        bne     $t8, $t9, MoveOutOfBoundsO
        #Checks for quit or skip or middle square if good goes to next
        #at this point we know the move its on the board
        
        la      $a0, board_numbers
        move    $a1, $s5
        li      $a2, OAsciiValue
        li      $a3, ONE
        jal     IsValidMove        
        move    $t0, $v0       
        #t0 holds the boolean to determine if the move was valid or not
        beq     $t0, $zero, PlayerOTurn
        
        #put value in board
        li      $t0, FOUR
        mul     $t1, $t0, $s5
        add     $t2, $t1, $s6
        li      $t0, OAsciiValue
        sw      $t0, 0($t2)
        la      $a0, board_numbers
        jal     PrintBoard
        addi    $s0, $s0, 1
        j       InGame

FirstPlayerFirstTurnCheck:
        li      $t1, MIDDLESQUARE
        bne     $s5, $t1, CheckMiddleStartDone   
        #Loops until the move isnt 12
        la      $a0, illegalMove
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        j       PlayerXTurn

MoveOutOfBoundsX:
        la      $a0, illegalLocation
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        j       PlayerXTurn

MoveOutOfBoundsO:
        la      $a0, illegalLocation
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        j       PlayerOTurn        
        
PlayerXCantMove:
        la      $a0, playerXNoMoves
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        j       PlayerOTurn

PlayerOCantMove:
        la      $a0, playerONoMoves
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        j       PlayerXTurn
               
IsTheGameOverX:
        beq     $s3, $zero, ExitGame
        j       PlayerXTurn

IsTheGameOverO:
        beq     $s2, $zero, ExitGame
        j       ContinueGame
        
PlayerXQuit:
        move    $s7, $zero
        j       ExitGame
        
PlayerOQuit:
        li      $s7, ONE
        j       ExitGame
        
PlayerXSkip:
        la      $a0, board_numbers
        jal     PrintBoard
        j       PlayerOTurn
        
PlayerOSkip:
        la      $a0, board_numbers
        jal     PrintBoard
        j       PlayerXTurn
             
ExitGame:
        la      $a0, gameTotal
        li      $v0, PRINT_STRING
        syscall
        la      $a0, newline
        syscall
        la      $a0, playerXTotal
        syscall
        move    $a0, $s1
        li      $v0, PRINT_INT
        syscall
        la      $a0, oneSpacebar
        li      $v0, PRINT_STRING
        syscall
        la      $a0, playerOTotal
        syscall
        move    $a0, $s0
        li      $v0, PRINT_INT
        syscall
        la      $a0, newline
        li      $v0, PRINT_STRING
        syscall
        beq     $s7, $zero, PrintPlayerXQuit
        li      $t0, ONE
        beq     $s7, $t0, PrintPlayerOQuit
        beq     $s0, $s1, Tie
        slt     $t1, $s0, $s1
        beq     $t1, $zero, PlayerOWinner
        j       PlayerXWinner
PrintPlayerXQuit:
        la      $a0, playerXQuit
        li      $v0, PRINT_STRING
        syscall
        j       RestoreGameRegs
        
PrintPlayerOQuit:
        la      $a0, playerOQuit
        li      $v0, PRINT_STRING
        syscall
        j       RestoreGameRegs
        
PlayerOWinner:
        la      $a0, playerOWins
        li      $v0, PRINT_STRING
        syscall
        j       RestoreGameRegs
        
PlayerXWinner:
        la      $a0, playerXWins
        li      $v0, PRINT_STRING
        syscall
        j       RestoreGameRegs
        
Tie:
        la      $a0, playerTie
        li      $v0, PRINT_STRING
        syscall
        j       RestoreGameRegs
        
RestoreGameRegs:
        #Restoring all registers back
        lw      $ra, 48($sp)   
        lw      $a3, 44($sp)
        lw      $a2, 40($sp)
        lw      $a1, 36($sp)
        lw      $a0, 32($sp)
        lw      $s7, 28($sp)
        lw      $s6, 24($sp)
        lw      $s5, 20($sp)
        lw      $s4, 16($sp)
        lw      $s3, 12($sp)
        lw      $s2, 8($sp)
        lw      $s1, 4($sp)
        lw      $s0, 0($sp)
        addi    $sp, $sp, 52
        jr      $ra
         
#
# Name:         CheckIfPlayerCanPlay
# Description:  Plays the game of British square game
#
# Arguments:    a0: the pointer to the first value in the board
#               a1: The current player ascii value
#               a2: The opponent players ascii value
# Returns:      v0 = 0 is the player cant play, 1 if the player can play        
         
CheckIfPlayerCanPlay:
        #Storing registers
        addi    $sp, $sp, -52 
        sw      $ra, 48($sp)
        sw      $a3, 44($sp)
        sw      $a2, 40($sp)
        sw      $a1, 36($sp)
        sw      $a0, 32($sp)
        sw      $s7, 28($sp)
        sw      $s6, 24($sp)
        sw      $s5, 20($sp)
        sw      $s4, 16($sp)
        sw      $s3, 12($sp)
        sw      $s2, 8($sp)
        sw      $s1, 4($sp)
        sw      $s0, 0($sp)
        
        move    $s0, $zero     
        #s0 will keep track what board number we are on
        move    $s1, $zero     
        #s1 is used to determine if the player can play or not
        move    $s2, $a0       
        #s2 holds board pointer
        move    $s3, $a1       
        #s3 hold current players ascii value
        move    $s4, $a2       
        #s4 holds the opponents ascii value
        li      $s5, TWENTYFIVE  
        #s5 is used to check if loop is over
                 
PlayerCheckingLoop:
        beq     $s0, $s5, EndPlayerCheckingLoop
        move    $a0, $s2
        move    $a1, $s0
        move    $a2, $s3
        move    $a3, $zero   
        jal     IsValidMove
        add     $s1, $s1, $v0
        addi    $s0, $s0, 1
        j       PlayerCheckingLoop
        
        
EndPlayerCheckingLoop:
        beq     $s1, $zero, PlayerCantMove
        li      $v0, ONE
        j       ExitCheckIfPlayerCanPlay
        
PlayerCantMove:
        move    $v0, $zero
        j       ExitCheckIfPlayerCanPlay

ExitCheckIfPlayerCanPlay:
        #Restoring all registers back
        lw      $ra, 48($sp)   
        lw      $a3, 44($sp)
        lw      $a2, 40($sp)
        lw      $a1, 36($sp)
        lw      $a0, 32($sp)
        lw      $s7, 28($sp)
        lw      $s6, 24($sp)
        lw      $s5, 20($sp)
        lw      $s4, 16($sp)
        lw      $s3, 12($sp)
        lw      $s2, 8($sp)
        lw      $s1, 4($sp)
        lw      $s0, 0($sp)
        addi    $sp, $sp, 52
        jr      $ra     
#
# Name:         IsValidMove
# Description:  Sees if the current move can be played or not and 
                #print an error message
#               if move is invalid
#
# Arguments:    a0: the pointer to the first value in the board
#               a1: The current players move
#               a2: The current player ascii value
#               a3: Boolean to tell if we are printing error msg or now,
                # 0 if not print, 1 if print
# Returns:      v0 = 0 the move is invalid and the function will print why 
#               v0 = 1 if the move is llegal
  
IsValidMove:
        #Storing registers
        addi    $sp, $sp, -52  
        sw      $ra, 48($sp)
        sw      $a3, 44($sp)
        sw      $a2, 40($sp)
        sw      $a1, 36($sp)
        sw      $a0, 32($sp)
        sw      $s7, 28($sp)
        sw      $s6, 24($sp)
        sw      $s5, 20($sp)
        sw      $s4, 16($sp)
        sw      $s3, 12($sp)
        sw      $s2, 8($sp)
        sw      $s1, 4($sp)
        sw      $s0, 0($sp)
        
        move    $s0, $a0       
        #s0 is the board
        move    $s1, $a1       
        #s1 is the current players move
        move    $s2, $a2       
        #s2 is the current players ascii value
        move    $s6, $a3
        li      $t0, XAsciiValue
        beq     $s2, $t0, s3ToOAsciiValue
        li      $s3, XAsciiValue
        j       IsValidMoveContinue

s3ToOAsciiValue:
        li      $s3, OAsciiValue
        j       IsValidMoveContinue
        
IsValidMoveContinue:
        li      $t0, FOUR
        mul     $t1, $t0, $s1
        add     $t2, $s0, $t1
        lw      $s4, 0($t2)   
        #s4 will be the value on the board at the current players check move
        beq     $s4, $s3, SquareTaken
        beq     $s4, $s2, SquareTaken
        #First check corner cases
        move    $s5, $zero    
        #s5 will change to be what sqaure number we will check for edge cases
        beq     $s1, $s5, ZeroSquare
        addi    $s5, $s5, 4
        beq     $s1, $s5, FourSquare
        addi    $s5, $s5, 16
        beq     $s1, $s5, TwentySquare
        addi    $s5, $s5, 4
        beq     $s1, $s5, TwentyFourSquare
        #Corner cases are done
        #Now we check top row squares
        move    $s5, $zero
        addi    $s5, $s5, 1
        beq     $s1, $s5, TopRow
        addi    $s5, $s5, 1
        beq     $s1, $s5, TopRow
        addi    $s5, $s5, 1
        beq     $s1, $s5, TopRow
        #Top Row check done
        #Now check bottom row
        move    $s5, $zero
        addi    $s5, $s5, 21
        beq     $s1, $s5, BottomRow
        addi    $s5, $s5, 1
        beq     $s1, $s5, BottomRow
        addi    $s5, $s5, 1
        beq     $s1, $s5, BottomRow
        #Bottom Row Check done
        #Now check left column
        move    $s5, $zero
        addi    $s5, $s5, 5
        beq     $s1, $s5, LeftColumn
        addi    $s5, $s5, 5
        beq     $s1, $s5, LeftColumn
        addi    $s5, $s5, 5
        beq     $s1, $s5, LeftColumn
        #Left column check done
        #Now check right column
        move    $s5, $zero
        addi    $s5, $s5, 9
        beq     $s1, $s5, RightColumn
        addi    $s5, $s5, 5
        beq     $s1, $s5, RightColumn
        addi    $s5, $s5, 5
        beq     $s1, $s5, RightColumn
        #right column check done
        #The only spaces not checked are the middle ones
        j       MiddleSquares
        
ExitIsValidMove:
        #Restoring all registers back
        lw      $ra, 48($sp)  
        lw      $a3, 44($sp)
        lw      $a2, 40($sp)
        lw      $a1, 36($sp)
        lw      $a0, 32($sp)
        lw      $s7, 28($sp)
        lw      $s6, 24($sp)
        lw      $s5, 20($sp)
        lw      $s4, 16($sp)
        lw      $s3, 12($sp)
        lw      $s2, 8($sp)
        lw      $s1, 4($sp)
        lw      $s0, 0($sp)
        addi    $sp, $sp, 52
        jr      $ra
   
SquareTaken:
        beq     $s6, $zero, DoNotPrintSquareTaken
        la      $a0, spaceNotOpen
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        move    $v0, $zero
        j       ExitIsValidMove
        
DoNotPrintSquareTaken:
        move    $v0, $zero
        j       ExitIsValidMove
        
SquareBlock:
        beq     $s6, $zero, DoNotPrintSquareBlock
        la      $a0, spaceBlocked
        li      $v0, FOUR
        syscall
        la      $a0, newline
        syscall
        move    $v0, $zero
        j       ExitIsValidMove
        
DoNotPrintSquareBlock:
        move    $v0, $zero
        j       ExitIsValidMove
        
ZeroSquare:
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove
        
FourSquare:
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 3
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 9
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove

TwentySquare:
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 15
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 21
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove

TwentyFourSquare:
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 19
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        move   $t1, $zero
        addi   $t1, $t1, 23
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove   
   
TopRow:
        li     $t0, FOUR
        addi   $t1, $s1, -1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock   
   
        li     $t0, FOUR
        addi   $t1, $s1, 1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        addi   $t1, $s1, 5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove
   
BottomRow:
        li     $t0, FOUR
        addi   $t1, $s1, -1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock   
   
        li     $t0, FOUR
        addi   $t1, $s1, 1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        addi   $t1, $s1, -5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove
   
LeftColumn:
        li     $t0, FOUR
        addi   $t1, $s1, -5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock   
   
        li     $t0, FOUR
        addi   $t1, $s1, 1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        addi   $t1, $s1, 5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove
   
RightColumn:
        li     $t0, FOUR
        addi   $t1, $s1, -5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock   
   
        li     $t0, FOUR
        addi   $t1, $s1, -1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $t0, FOUR
        addi   $t1, $s1, 5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove

MiddleSquares:
        li     $t0, FOUR
        addi   $t1, $s1, -1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock   
   
        li     $t0, FOUR
        addi   $t1, $s1, 1
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
         li     $t0, FOUR
        addi   $t1, $s1, -5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
         
        li     $t0, FOUR
        addi   $t1, $s1, 5
        mul    $t2, $t0, $t1
        add    $t3, $s0, $t2
        lw     $s4, 0($t3)
        beq    $s4, $s3, SquareBlock
        
        li     $v0, ONE
        j      ExitIsValidMove 
         