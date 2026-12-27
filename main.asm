;          RESTAURANT ORDER MANAGEMENT SYSTEM
; =====================================================
; This program displays a restaurant menu.
; The user selects an item by entering a number.
; Then the user enters the quantity of that item.
; The price is multiplied by the quantity.
; The amount is added into the subtotal.
; The user can order again and again.
; When the user selects Bill, the program shows
; total items, subtotal, discount and final bill.
; If subtotal is more than 1000, discount is 10%.

org 100h
jmp start

; ---------------- DATA SECTION ----------------
menu db 13,10,'=== RESTAURANT MENU ===',13,10
     db '1. Burger     - Rs 300',13,10
     db '2. Pizza      - Rs 800',13,10
     db '3. Biryani    - Rs 350',13,10
     db '4. Fries      - Rs 200',13,10
     db '5. Cold Drink - Rs 100',13,10
     db '6. Tea        - Rs 80',13,10
     db '7. Bill / Exit',13,10
     db 'Enter your choice: $'

qtymsg  db 13,10,'Enter quantity: $'
added   db 13,10,'Item added to your order!',13,10,'$'
invalid db 13,10,'Invalid choice! Try again.',13,10,'$'

billmsg db 13,10,13,10,'=== YOUR BILL ===',13,10,'$'
itemsmsg db 'Total Items: $'
submsg   db 13,10,'Subtotal: Rs $'
discmsg  db 13,10,'Discount: Rs $'
totalmsg db 13,10,'Total Amount: Rs $'
thanks   db 13,10,13,10,'Thank you for visiting!',13,10,'$'
newline  db 13,10,'$'

price    dw 0   ; price of selected item
subtotal dw 0   ; total before discount
discount dw 0   ; discount amount
final    dw 0   ; total after discount
count    dw 0   ; total number of items

; ---------------- CODE SECTION ----------------
start:

; ----- Show menu on screen -----
lea dx, menu
mov ah, 09h
int 21h

; ----- Take choice from user -----
mov ah, 01h
int 21h
sub al, '0'        ; convert ASCII into number

; ----- Check user choice -----
cmp al, 7
je bill
cmp al, 1
je burger
cmp al, 2
je pizza
cmp al, 3
je biryani
cmp al, 4
je fries
cmp al, 5
je drink
cmp al, 6
je tea

; ----- If choice is wrong -----
lea dx, invalid
mov ah, 09h
int 21h
jmp start

; ----- Set price of every item -----
burger:
mov price, 300
jmp quantity

pizza:
mov price, 800
jmp quantity

biryani:
mov price, 350
jmp quantity

fries:
mov price, 200
jmp quantity

drink:
mov price, 100
jmp quantity

tea:
mov price, 80
jmp quantity

; ----- Ask quantity from user -----
quantity:
lea dx, qtymsg
mov ah, 09h
int 21h

mov ah, 01h
int 21h
sub al, '0'
mov ah, 0

; ----- Add quantity into total items -----
add count, ax

; ----- Multiply price x quantity -----
mul price

; ----- Add amount into subtotal -----
add subtotal, ax

lea dx, added
mov ah, 09h
int 21h

; ----- Show menu again -----
jmp start

; ---------------- BILL SECTION ----------------
bill:
; ----- Check discount -----
cmp subtotal, 1000
jbe no_discount

; Discount = subtotal / 10
mov ax, subtotal
mov dx, 0
mov bx, 10
div bx
mov discount, ax
jmp make_final

no_discount:
mov discount, 0

make_final:
mov ax, subtotal
sub ax, discount
mov final, ax

; ----- Print bill heading -----
lea dx, billmsg
mov ah, 09h
int 21h

; ----- Print total items -----
lea dx, itemsmsg
mov ah, 09h
int 21h
mov ax, count
call print_num

; ----- Print subtotal -----
lea dx, submsg
mov ah, 09h
int 21h
mov ax, subtotal
call print_num

; ----- Print discount -----
lea dx, discmsg
mov ah, 09h
int 21h
mov ax, discount
call print_num

; ----- Print final total -----
lea dx, totalmsg
mov ah, 09h
int 21h
mov ax, final
call print_num

; ----- Print thank you message -----
lea dx, thanks
mov ah, 09h
int 21h
ret
; PRINT NUMBER PROCEDURE
; This procedure prints a number stored in AX.
; It divides the number by 10 again and again.
; Digits are pushed on stack and then printed
; in correct order.
print_num:
mov cx, 0
mov bx, 10
cmp ax, 0
jne divide
mov dl, '0'
mov ah, 02h
int 21h
ret

divide:
mov dx, 0
div bx
push dx
inc cx
cmp ax, 0
jne divide

print_loop:
pop dx
add dl, '0'
mov ah, 02h
int 21h
loop print_loop
ret
