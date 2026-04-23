INCLUDE Irvine32.inc

.data

;----------- System Header -------------------
systemHeader BYTE "================================================",0ah
             BYTE "     PARKING MANAGEMENT SYSTEM",0ah
             BYTE "================================================",0ah,0

;----------- Login Page Header -------------------
loginHeader BYTE "================================================",0ah
            BYTE "          ADMIN LOGIN PANEL",0ah
            BYTE "================================================",0ah,0

;----------- Credentials -------------------
correctUser BYTE "Coal Project",0
correctPass BYTE "OwaisGOAT",0

;---------------- Login System ----------------------
loginName BYTE 50 DUP(?)
loginPass BYTE 50 DUP(?)
welcomeText BYTE "Welcome, ",0
passPrompt BYTE "Enter Password: ",0
namePrompt BYTE "Enter Admin ID: ",0
loginFail  BYTE "Invalid Admin ID or Password!",0
attemptsRemain BYTE "Attempts remaining: ",0
accessDenied BYTE "Access Denied! Maximum attempts reached.",0
loginAttempts DWORD 0
maxAttempts DWORD 3

;---------------- License Plate Storage ----------------------
PLATE_SIZE = 20
MAX_VEHICLES = 10
licensePlates BYTE MAX_VEHICLES * PLATE_SIZE DUP(0)
vehicleTypes BYTE MAX_VEHICLES DUP(0)
tempPlate BYTE PLATE_SIZE DUP(0)
searchPlate BYTE PLATE_SIZE DUP(0)
platePromptRik BYTE "Enter License Plate Number (Format: AA-000): ",0
platePromptCar BYTE "Enter License Plate Number (Format: AAA-000): ",0
platePromptBus BYTE "Enter License Plate Number (Format: AA-0000): ",0
platePromptSearch BYTE "Enter License Plate Number: ",0
plateExists BYTE "ERROR: This License Plate is already parked!",0
plateAddedSuccess BYTE "--> Vehicle Added Successfully! License Plate: ",0
plateFound BYTE "Vehicle FOUND! ",0
plateNotFound BYTE "Vehicle with this number plate is NOT parked.",0
vehicleInfo BYTE "Vehicle Type: ",0
plateInfo BYTE "License Plate: ",0
invalidFormat BYTE "ERROR: Invalid plate format! Please follow the correct format.",0

;---------------- Color ----------------------
fore DWORD 11
back DWORD 0

;---------------- Menu and Messages ----------------------
menu BYTE "***************** MENU *********************",0ah,0ah
     BYTE "         ----- PRICE LIST -----",0ah
     BYTE "         Rikshaw: $20",0ah
     BYTE "         Car:     $50",0ah
     BYTE "         Bus:     $100",0ah
     BYTE "         -----------------------",0ah,0ah
menu1 BYTE ' (1) for Rikshaw ',0ah
menu2 BYTE ' (2) for Car ',0ah
menu3 BYTE ' (3) for Bus ',0ah
menu4 BYTE ' (4) to Show the Record ',0ah
menu5 BYTE ' (5) to Clear the Records ',0ah
m3 BYTE " (6) to Remove Vehicle ",0ah
menu7 BYTE ' (7) to Search by License Plate ',0ah
menu6 BYTE ' (8) to Exit ',0

my0 BYTE " (1) Remove by License Plate",0ah,0
my1 BYTE " (2) Return to Menu ",0ah,0

msg0 BYTE ' --> Parking Is Full',0
msg1 BYTE ' --> Wrong input',0

my3 BYTE "--> Vehicle Removed Successfully ",0
my4 BYTE "--> Vehicle with this plate is NOT parked ",0
my5 BYTE "--> No vehicles are currently parked ",0
removePrompt BYTE "Enter License Plate to Remove: ",0

msg2 BYTE ' Rikshaw ',0
msg3 BYTE ' Car ',0
msg4 BYTE ' Bus ',0
msg5 BYTE ' --- Record --- ',0

p4 BYTE ' ---> Total Capacity : ',0
p5 BYTE ' Vehicles ',0ah,0

msg6 BYTE ' The Total Amount is : $',0
msg7 BYTE ' The Total Numbers of Vehicles Parked : ',0
msg8 BYTE ' The Total Number of Rikshaws Parked : ',0
msg9 BYTE ' The Total Number of Cars Parked : ',0
msg10 BYTE ' The Total Number of Buses Parked : ',0

Choose BYTE "Enter Choice : ",0
msg12 BYTE ' *** Records Deleted Successfully *** ',0
final BYTE " --> Thanks For Using My Application ",0

;---------------- Variables ----------------------
amount DWORD 0
count DWORD 0
TOTAL DWORD 0
totalCapacity DWORD 10
x DWORD 0
y DWORD 0
z DWORD 0

.code

;---------------------------------------------------
; Display System Header
;---------------------------------------------------
displayHeader PROC
    mov edx, OFFSET systemHeader
    call WriteString
    call crlf
    ret
displayHeader ENDP

;---------------------------------------------------
; Login Procedure
;---------------------------------------------------
login PROC
    ; Display login header
    mov edx, OFFSET loginHeader
    call WriteString
    call crlf
   
login_retry:
    mov eax, loginAttempts
    cmp eax, maxAttempts
    jae max_attempts_reached

    mov edx, OFFSET namePrompt
    call WriteString
    mov edx, OFFSET loginName
    mov ecx, 50
    call ReadString

    mov esi, OFFSET loginName
sanitize_name:
    mov al, [esi]
    cmp al, 0Dh
    je make_zero_name
    cmp al, 0Ah
    je make_zero_name
    cmp al, 0
    je name_sanitized
    inc esi
    jmp sanitize_name
make_zero_name:
    mov byte ptr [esi], 0
name_sanitized:

    mov edx, OFFSET passPrompt
    call WriteString
    mov edx, OFFSET loginPass
    mov ecx, 50
    call ReadString

    mov esi, OFFSET loginPass
sanitize_pass:
    mov al, [esi]
    cmp al, 0Dh
    je make_zero_pass
    cmp al, 0Ah
    je make_zero_pass
    cmp al, 0
    je pass_sanitized
    inc esi
    jmp sanitize_pass
make_zero_pass:
    mov byte ptr [esi], 0
pass_sanitized:

    mov esi, OFFSET loginName
    mov edi, OFFSET correctUser
cmp_user:
    mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne badLogin
    cmp al, 0
    je user_ok
    inc esi
    inc edi
    jmp cmp_user

user_ok:
    mov esi, OFFSET loginPass
    mov edi, OFFSET correctPass
cmp_pass:
    mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne badLogin
    cmp al, 0
    je login_success
    inc esi
    inc edi
    jmp cmp_pass

badLogin:
    inc loginAttempts
    mov edx, OFFSET loginFail
    call WriteString
    call crlf
   
    mov eax, maxAttempts
    sub eax, loginAttempts
    cmp eax, 0
    je max_attempts_reached
   
    mov edx, OFFSET attemptsRemain
    call WriteString
    call WriteDec
    call crlf
    call crlf
    jmp login_retry

max_attempts_reached:
    mov edx, OFFSET accessDenied
    call WriteString
    call crlf
    exit

login_success:
    call clrscr
    call displayHeader
    mov edx, OFFSET welcomeText
    call WriteString
    mov edx, OFFSET loginName
    call WriteString
    call crlf
    call crlf
    call WaitMsg
    call clrscr
    ret
login ENDP

;---------------------------------------------------
; Set Color
;---------------------------------------------------
setcolor PROC
    mov eax, back
    mov ebx, 16
    mul ebx
    add eax, fore
    call SetTextColor
    ret
setcolor ENDP

;---------------------------------------------------
; Show Menu
;---------------------------------------------------
ShowMenu PROC
    call displayHeader
   
    mov edx, OFFSET welcomeText
    call WriteString
    mov edx, OFFSET loginName
    call WriteString
    call crlf
    call crlf

    mov edx, OFFSET p4
    call WriteString
    mov eax, totalCapacity
    call WriteDec
    mov edx, OFFSET p5
    call WriteString
    call crlf
    mov edx, OFFSET menu
    call WriteString
    call crlf
    call crlf

    mov edx, OFFSET Choose
    call WriteString
    call ReadInt
    call select
    ret
ShowMenu ENDP

;---------------------------------------------------
; Select Procedure
;---------------------------------------------------
select PROC
    cmp eax,0
    je clearScr
    cmp eax,1
    je rikshw
    cmp eax,2
    je car
    cmp eax,3
    je bus
    cmp eax,4
    je rec
    cmp eax,5
    je del
    cmp eax,6
    je rem
    cmp eax,7
    je searchVehicle
    cmp eax,8
    je exit_app

    mov edx, OFFSET msg1
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret

clearScr:
    call clrscr
    call ShowMenu
    ret

exit_app:
    call clrscr
    call displayHeader
    mov edx, OFFSET final
    call WriteString
    call crlf
    exit
select ENDP

;---------------------------------------------------
; Sanitize Plate Input
;---------------------------------------------------
sanitizePlate PROC
    push esi
    push eax
   
    mov esi, edx
sanitize_plate_loop:
    mov al, [esi]
    cmp al, 0Dh
    je make_zero_plate
    cmp al, 0Ah
    je make_zero_plate
    cmp al, 0
    je plate_sanitized
    inc esi
    jmp sanitize_plate_loop
make_zero_plate:
    mov byte ptr [esi], 0
plate_sanitized:
    pop eax
    pop esi
    ret
sanitizePlate ENDP

;---------------------------------------------------
; Validate Rikshaw Plate (AA-000)
;---------------------------------------------------
validateRikshawPlate PROC
    push esi
    push eax
    push ebx
   
    mov esi, edx
   
    ; Check length (should be 6: AA-000)
    mov ebx, 0
count_chars_rik:
    mov al, [esi]
    cmp al, 0
    je check_length_rik
    inc ebx
    inc esi
    jmp count_chars_rik
   
check_length_rik:
    cmp ebx, 6
    jne invalid_rik
   
    ; Reset to start
    mov esi, edx
   
    ; Check format: AA-000
    ; Position 0: Letter
    mov al, [esi]
    cmp al, 'A'
    jl invalid_rik
    cmp al, 'Z'
    jg check_lower1_rik
    jmp pos1_rik
check_lower1_rik:
    cmp al, 'a'
    jl invalid_rik
    cmp al, 'z'
    jg invalid_rik
   
pos1_rik:
    ; Position 1: Letter
    inc esi
    mov al, [esi]
    cmp al, 'A'
    jl invalid_rik
    cmp al, 'Z'
    jg check_lower2_rik
    jmp pos2_rik
check_lower2_rik:
    cmp al, 'a'
    jl invalid_rik
    cmp al, 'z'
    jg invalid_rik
   
pos2_rik:
    ; Position 2: Hyphen
    inc esi
    mov al, [esi]
    cmp al, '-'
    jne invalid_rik
   
    ; Position 3,4,5: Digits
    inc esi
    mov ebx, 3
check_digits_rik:
    mov al, [esi]
    cmp al, '0'
    jl invalid_rik
    cmp al, '9'
    jg invalid_rik
    inc esi
    dec ebx
    cmp ebx, 0
    jne check_digits_rik
   
    ; Valid
    pop ebx
    pop eax
    pop esi
    mov eax, 1
    ret
   
invalid_rik:
    pop ebx
    pop eax
    pop esi
    mov eax, 0
    ret
validateRikshawPlate ENDP

;---------------------------------------------------
; Validate Car Plate (AAA-000)
;---------------------------------------------------
validateCarPlate PROC
    push esi
    push eax
    push ebx
   
    mov esi, edx
   
    ; Check length (should be 7: AAA-000)
    mov ebx, 0
count_chars_car:
    mov al, [esi]
    cmp al, 0
    je check_length_car
    inc ebx
    inc esi
    jmp count_chars_car
   
check_length_car:
    cmp ebx, 7
    jne invalid_car
   
    ; Reset to start
    mov esi, edx
   
    ; Position 0,1,2: Letters
    mov ebx, 3
check_letters_car:
    mov al, [esi]
    cmp al, 'A'
    jl check_lower_car
    cmp al, 'Z'
    jg check_lower_car
    jmp next_letter_car
check_lower_car:
    cmp al, 'a'
    jl invalid_car
    cmp al, 'z'
    jg invalid_car
next_letter_car:
    inc esi
    dec ebx
    cmp ebx, 0
    jne check_letters_car
   
    ; Position 3: Hyphen
    mov al, [esi]
    cmp al, '-'
    jne invalid_car
    inc esi
   
    ; Position 4,5,6: Digits
    mov ebx, 3
check_digits_car:
    mov al, [esi]
    cmp al, '0'
    jl invalid_car
    cmp al, '9'
    jg invalid_car
    inc esi
    dec ebx
    cmp ebx, 0
    jne check_digits_car
   
    ; Valid
    pop ebx
    pop eax
    pop esi
    mov eax, 1
    ret
   
invalid_car:
    pop ebx
    pop eax
    pop esi
    mov eax, 0
    ret
validateCarPlate ENDP

;---------------------------------------------------
; Validate Bus Plate (AA-0000)
;---------------------------------------------------
validateBusPlate PROC
    push esi
    push eax
    push ebx
   
    mov esi, edx
   
    ; Check length (should be 7: AA-0000)
    mov ebx, 0
count_chars_bus:
    mov al, [esi]
    cmp al, 0
    je check_length_bus
    inc ebx
    inc esi
    jmp count_chars_bus
   
check_length_bus:
    cmp ebx, 7
    jne invalid_bus
   
    ; Reset to start
    mov esi, edx
   
    ; Position 0,1: Letters
    mov ebx, 2
check_letters_bus:
    mov al, [esi]
    cmp al, 'A'
    jl check_lower_bus
    cmp al, 'Z'
    jg check_lower_bus
    jmp next_letter_bus
check_lower_bus:
    cmp al, 'a'
    jl invalid_bus
    cmp al, 'z'
    jg invalid_bus
next_letter_bus:
    inc esi
    dec ebx
    cmp ebx, 0
    jne check_letters_bus
   
    ; Position 2: Hyphen
    mov al, [esi]
    cmp al, '-'
    jne invalid_bus
    inc esi
   
    ; Position 3,4,5,6: Digits
    mov ebx, 4
check_digits_bus:
    mov al, [esi]
    cmp al, '0'
    jl invalid_bus
    cmp al, '9'
    jg invalid_bus
    inc esi
    dec ebx
    cmp ebx, 0
    jne check_digits_bus
   
    ; Valid
    pop ebx
    pop eax
    pop esi
    mov eax, 1
    ret
   
invalid_bus:
    pop ebx
    pop eax
    pop esi
    mov eax, 0
    ret
validateBusPlate ENDP

;---------------------------------------------------
; Check If Plate Exists
;---------------------------------------------------
checkPlateExists PROC
    push ebx
    push ecx
    push esi
    push edi

    mov eax, count
    cmp eax, 0
    je not_found_check
   
    mov ecx, eax
    mov ebx, 0

check_each_plate:
    push eax
    mov eax, ebx
    mov edi, PLATE_SIZE
    imul edi
    lea esi, licensePlates
    add esi, eax
    pop eax
   
    push ebx
    push ecx
    lea edi, tempPlate
   
compare_chars_loop:
    mov al, [esi]
    mov ah, [edi]
   
    cmp al, 0
    jne check_if_match
    cmp ah, 0
    je found_perfect_match
    jmp not_this_one
   
check_if_match:
    cmp al, ah
    jne not_this_one
   
    inc esi
    inc edi
    jmp compare_chars_loop

not_this_one:
    pop ecx
    pop ebx
    inc ebx
    cmp ebx, ecx
    jl check_each_plate
    jmp not_found_check

found_perfect_match:
    pop ecx
    pop ebx
    mov eax, ebx
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

not_found_check:
    pop edi
    pop esi
    pop ecx
    pop ebx
    mov eax, -1
    ret
checkPlateExists ENDP

;---------------------------------------------------
; Store License Plate
;---------------------------------------------------
storePlate PROC
    push ebx
    push ecx
    push esi
    push edi
    push eax

    mov ebx, count
    dec ebx
   
    lea esi, vehicleTypes
    add esi, ebx
    pop eax
    push eax
    mov [esi], al

    mov eax, ebx
    mov ecx, PLATE_SIZE
    imul ecx
    lea esi, licensePlates
    add esi, eax

    lea edi, tempPlate
    mov ecx, PLATE_SIZE
copy_chars:
    mov al, [edi]
    mov [esi], al
    cmp al, 0
    je done_copy
    inc esi
    inc edi
    loop copy_chars

done_copy:
    pop eax
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
storePlate ENDP

;---------------------------------------------------
; Rikshaw Entry
;---------------------------------------------------
rikshw PROC
    cmp count, 10
    jae full_rik

retry_rik:
    call crlf
    mov edx, OFFSET platePromptRik
    call WriteString
   
    push ecx
    push edi
    lea edi, tempPlate
    mov ecx, PLATE_SIZE
    mov al, 0
clear_temp:
    mov [edi], al
    inc edi
    loop clear_temp
    pop edi
    pop ecx
   
    mov edx, OFFSET tempPlate
    mov ecx, PLATE_SIZE
    call ReadString
   
    mov edx, OFFSET tempPlate
    call sanitizePlate
   
    ; Validate format
    mov edx, OFFSET tempPlate
    call validateRikshawPlate
    cmp eax, 0
    je invalid_format_rik
   
    call checkPlateExists
    cmp eax, -1
    jne plate_exists_rik
   
    add amount, 20
    inc count
    inc x
    dec totalCapacity
   
    mov al, 1
    call storePlate
   
    call crlf
    mov edx, OFFSET plateAddedSuccess
    call WriteString
    mov edx, OFFSET tempPlate
    call WriteString
    call crlf
    call WaitMsg
   
    call clrscr
    call ShowMenu
    ret

invalid_format_rik:
    call crlf
    mov edx, OFFSET invalidFormat
    call WriteString
    call crlf
    jmp retry_rik

plate_exists_rik:
    call crlf
    mov edx, OFFSET plateExists
    call WriteString
    call crlf
    jmp retry_rik

full_rik:
    call crlf
    mov edx, OFFSET msg0
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret
rikshw ENDP

;---------------------------------------------------
; Car Entry
;---------------------------------------------------
car PROC
    cmp count, 10
    jae full_car

retry_car:
    call crlf
    mov edx, OFFSET platePromptCar
    call WriteString
   
    push ecx
    push edi
    lea edi, tempPlate
    mov ecx, PLATE_SIZE
    mov al, 0
clear_temp_car:
    mov [edi], al
    inc edi
    loop clear_temp_car
    pop edi
    pop ecx
   
    mov edx, OFFSET tempPlate
    mov ecx, PLATE_SIZE
    call ReadString
   
    mov edx, OFFSET tempPlate
    call sanitizePlate
   
    ; Validate format
    mov edx, OFFSET tempPlate
    call validateCarPlate
    cmp eax, 0
    je invalid_format_car
   
    call checkPlateExists
    cmp eax, -1
    jne plate_exists_car
   
    add amount, 50
    inc count
    inc y
    dec totalCapacity
   
    mov al, 2
    call storePlate
   
    call crlf
    mov edx, OFFSET plateAddedSuccess
    call WriteString
    mov edx, OFFSET tempPlate
    call WriteString
    call crlf
    call WaitMsg
   
    call clrscr
    call ShowMenu
    ret

invalid_format_car:
    call crlf
    mov edx, OFFSET invalidFormat
    call WriteString
    call crlf
    jmp retry_car

plate_exists_car:
    call crlf
    mov edx, OFFSET plateExists
    call WriteString
    call crlf
    jmp retry_car

full_car:
    call crlf
    mov edx, OFFSET msg0
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret
car ENDP

;---------------------------------------------------
; Bus Entry
;---------------------------------------------------
bus PROC
    cmp count, 10
    jae full_bus
   
    call crlf
    mov edx, OFFSET platePromptBus
    call WriteString
   
    push ecx
    push edi
    lea edi, tempPlate
    mov ecx, PLATE_SIZE
    mov al, 0
clear_temp_bus:
    mov [edi], al
    inc edi
    loop clear_temp_bus
    pop edi
    pop ecx
   
    mov edx, OFFSET tempPlate
    mov ecx, PLATE_SIZE
    call ReadString
   
    mov edx, OFFSET tempPlate
    call sanitizePlate
   
    ; Validate format
    mov edx, OFFSET tempPlate
    call validateBusPlate
    cmp eax, 0
    je invalid_format_bus
   
    call checkPlateExists
    cmp eax, -1
    jne plate_exists_bus
   
    add amount, 100
    inc count
    inc z
    dec totalCapacity
   
    mov al, 3
    call storePlate
   
    call crlf
    mov edx, OFFSET plateAddedSuccess
    call WriteString
    mov edx, OFFSET tempPlate
    call WriteString
    call crlf
    call WaitMsg
   
    call clrscr
    call ShowMenu
    ret

invalid_format_bus:
    call crlf
    mov edx, OFFSET invalidFormat
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret

plate_exists_bus:
    call crlf
    mov edx, OFFSET plateExists
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret

full_bus:
    call crlf
    mov edx, OFFSET msg0
    call WriteString
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret
bus ENDP

;---------------------------------------------------
; Show Record
;---------------------------------------------------
rec PROC
    call crlf
    mov edx, OFFSET msg5
    call WriteString
    call crlf

    mov edx, OFFSET msg6
    call WriteString
    mov eax, amount
    call WriteDec
    call crlf

    mov edx, OFFSET msg7
    call WriteString
    mov eax, count
    call WriteDec
    call crlf

    mov edx, OFFSET msg8
    call WriteString
    mov eax, x
    call WriteDec
    call crlf

    mov edx, OFFSET msg9
    call WriteString
    mov eax, y
    call WriteDec
    call crlf

    mov edx, OFFSET msg10
    call WriteString
    mov eax, z
    call WriteDec
    call crlf
    call crlf

    call WaitMsg
    call clrscr
    call ShowMenu
    ret
rec ENDP

;---------------------------------------------------
; Clear Records
;---------------------------------------------------
del PROC
    call crlf
    mov edx, OFFSET msg12
    call WriteString
    call crlf
    call crlf
   
    mov amount, 0
    mov count, 0
    mov totalCapacity, 10
    mov x, 0
    mov y, 0
    mov z, 0
   
    push ecx
    push edi
    push eax
    lea edi, licensePlates
    mov ecx, MAX_VEHICLES * PLATE_SIZE
    mov al, 0
clear_all_plates:
    mov [edi], al
    inc edi
    loop clear_all_plates
    pop eax
    pop edi
    pop ecx
   
    push ecx
    push edi
    push eax
    lea edi, vehicleTypes
    mov ecx, MAX_VEHICLES
    mov al, 0
clear_all_types:
    mov [edi], al
    inc edi
    loop clear_all_types
    pop eax
    pop edi
    pop ecx
   
    call WaitMsg
    call clrscr
    call ShowMenu
    ret
del ENDP

;---------------------------------------------------
; Search Vehicle
;---------------------------------------------------
searchVehicle PROC
    call crlf
    mov edx, OFFSET platePromptSearch
    call WriteString
   
    push ecx
    push edi
    lea edi, searchPlate
    mov ecx, PLATE_SIZE
    mov al, 0
clear_search:
    mov [edi], al
    inc edi
    loop clear_search
    pop edi
    pop ecx
   
    mov edx, OFFSET searchPlate
    mov ecx, PLATE_SIZE
    call ReadString
   
    mov edx, OFFSET searchPlate
    call sanitizePlate
   
    push ecx
    push esi
    push edi
    lea esi, searchPlate
    lea edi, tempPlate
    mov ecx, PLATE_SIZE
copy_search:
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    loop copy_search
    pop edi
    pop esi
    pop ecx
   
    call checkPlateExists
    cmp eax, -1
    je not_found_search

    call crlf
    mov edx, OFFSET plateFound
    call WriteString
    call crlf
    call crlf
   
    mov edx, OFFSET plateInfo
    call WriteString
   
    mov ebx, eax
   
    mov eax, ebx
    mov ecx, PLATE_SIZE
    imul ecx
    lea esi, licensePlates
    add esi, eax
    mov edx, esi
    call WriteString
    call crlf
   
    mov edx, OFFSET vehicleInfo
    call WriteString
   
    lea esi, vehicleTypes
    add esi, ebx
    movzx eax, byte ptr [esi]
   
    cmp eax, 1
    je show_rikshaw
    cmp eax, 2
    je show_car
    cmp eax, 3
    je show_bus
   
show_rikshaw:
    mov edx, OFFSET msg2
    call WriteString
    jmp search_done
   
show_car:
    mov edx, OFFSET msg3
    call WriteString
    jmp search_done
   
show_bus:
    mov edx, OFFSET msg4
    call WriteString
    jmp search_done

not_found_search:
    call crlf
    mov edx, OFFSET plateNotFound
    call WriteString
    call crlf

search_done:
    call crlf
    call WaitMsg
    call clrscr
    call ShowMenu
    ret
searchVehicle ENDP

;---------------------------------------------------
; Remove Vehicle By Plate
;---------------------------------------------------
removeVehicleByPlate PROC
    push ebx
    push ecx
    push esi
    push edi
    push eax

    mov ebx, eax
   
    lea esi, vehicleTypes
    add esi, ebx
    mov al, [esi]
   
    cmp al, 1
    je remove_rikshaw_count
    cmp al, 2
    je remove_car_count
    cmp al, 3
    je remove_bus_count
    jmp remove_done

remove_rikshaw_count:
    dec x
    sub amount, 20
    jmp update_common

remove_car_count:
    dec y
    sub amount, 50
    jmp update_common

remove_bus_count:
    dec z
    sub amount, 100
    jmp update_common

update_common:
    dec count
    inc totalCapacity
   
    mov ecx, count
    cmp ebx, ecx
    jae remove_done
   
shift_plates:
    push ebx
    push ecx
   
    mov eax, ebx
    inc eax
    mov ecx, PLATE_SIZE
    imul ecx
    lea esi, licensePlates
    add esi, eax
   
    mov eax, ebx
    mov ecx, PLATE_SIZE
    imul ecx
    lea edi, licensePlates
    add edi, eax
   
    mov ecx, PLATE_SIZE
copy_plate_shift:
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    loop copy_plate_shift
   
    pop ecx
    pop ebx
   
    lea esi, vehicleTypes
    add esi, ebx
    inc esi
    mov al, [esi]
    dec esi
    mov [esi], al
   
    inc ebx
    cmp ebx, ecx
    jl shift_plates

remove_done:
    mov eax, count
    mov ecx, PLATE_SIZE
    imul ecx
    lea edi, licensePlates
    add edi, eax
    mov ecx, PLATE_SIZE
    mov al, 0
clear_last_plate:
    mov [edi], al
    inc edi
    loop clear_last_plate
   
    lea edi, vehicleTypes
    mov eax, count
    add edi, eax
    mov byte ptr [edi], 0
   
    pop eax
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
removeVehicleByPlate ENDP

;---------------------------------------------------
; Remove Vehicle Menu
;---------------------------------------------------
rem PROC
rem_loop:
    call clrscr
    call displayHeader
    call crlf
    mov edx, OFFSET my0
    call WriteString
    mov edx, OFFSET my1
    call WriteString
    call crlf

    mov edx, OFFSET Choose
    call WriteString
    call ReadInt

    cmp eax,1
    je rem_by_plate
    cmp eax,2
    je returnMenu

    mov edx, OFFSET msg1
    call WriteString
    call crlf
    call WaitMsg
    jmp rem_loop

rem_by_plate:
    mov eax, count
    cmp eax, 0
    je no_vehicles
   
    call crlf
    mov edx, OFFSET removePrompt
    call WriteString
   
    push ecx
    push edi
    lea edi, tempPlate
    mov ecx, PLATE_SIZE
    mov al, 0
clear_temp_rem:
    mov [edi], al
    inc edi
    loop clear_temp_rem
    pop edi
    pop ecx
   
    mov edx, OFFSET tempPlate
    mov ecx, PLATE_SIZE
    call ReadString
   
    mov edx, OFFSET tempPlate
    call sanitizePlate
   
    call checkPlateExists
    cmp eax, -1
    je not_parked
   
    call removeVehicleByPlate
   
    call crlf
    mov edx, OFFSET my3
    call WriteString
    call crlf
    call WaitMsg
    jmp rem_loop

no_vehicles:
    call crlf
    mov edx, OFFSET my5
    call WriteString
    call crlf
    call WaitMsg
    jmp rem_loop

not_parked:
    call crlf
    mov edx, OFFSET my4
    call WriteString
    call crlf
    call WaitMsg
    jmp rem_loop

returnMenu:
    call clrscr
    call ShowMenu
    ret
rem ENDP

;---------------------------------------------------
; Main
;---------------------------------------------------
main PROC
    call clrscr
    call setcolor
    call login
    call ShowMenu
    exit
main ENDP

END main
