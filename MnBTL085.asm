#Chuong trinh: Nhan hai so thuc cham dong chinh xac don
#Data segment
	.data
#Cac dinh nghia bien
multiplicand:	.space	4
multiplier:	.space 	4
result:		.space 	4
fileName:	.asciiz	"FLOAT2.BIN"
file_err:	.asciiz "Cannot open file"
fdescr:		.word 	0
daunhan:	.asciiz  " x "
daubang:	.asciiz  " = "
exp_err:	.asciiz	 "exponent overflow"
#Cac cau nhac nhap du lieu
#Code segment
	.text
main:	
#Nhap (syscall)
#Xu ly
	#Mo file
	addi	$v0, $zero, 13		#syscall open file
	la	$a0, fileName		#a0: chua ten file
	addi	$a1, $zero, 0		#a1: =0 dung de doc file, =1 dung de ghi file
	syscall 
	
	#Kiem tra file da mo thanh cong chua
	bgez 	$v0, opened
	la	$a0, file_err
	addi	$v0, $zero, 4
	syscall
	
opened:
	sw	$v0, fdescr		#Luu file description
	
	#Doc file
	 #Doc so thuc dau cham dong chinh xac don thu nhat o dang nhi phan
	lw	$a0, fdescr		#a0: chua file description
	la	$a1, multiplicand	#a1: chua dia chi buffer de ghi du lieu tu file vao
	addi	$a2, $zero, 4		#a2: so thuc nen can lay 4 bytes
	addi	$v0, $zero, 14		#syscall doc file
	syscall 
	 #Doc so thuc dau cham dong chinh xac don thu hai o dang nhi phan tiep theo
	la	$a1, multiplier		#a1: chua dia chi buffer de ghi du lieu tu file vao
	addi	$v0, $zero, 14		#syscall doc file
	syscall 
	
	#Dong file
	addi	$v0, $zero, 16		#syscall dong file
	syscall 
	
	#Xu ly du lieu		
	#s1: multiplicand/sign_cand/sign_result,	s3: exponent_cand/exponent_result, 	s5: fraction_cand/mantissa_cand/mantissa_result
	#s2: multiplier  /sign_er,			s4: exponent_er  /127,			s6: fraction_er  /mantissa_er
	
	lw	$s1, multiplicand	#Tai du lieu vao thanh ghi
	lw	$s2, multiplier
	 
	 
	 #Lay cac bit exponent cua multiplicand và multiplier
	 #Thuc hien lay 8-bit exponent cua multiplicand
	srl	$s3, $s1, 23		#Bo 23 bit cuoi
	andi	$s3, $s3, 0x000000FF	#Bo 1 bit dau de lay 8 bit exponent
	 #Thuc hien lay 8-bit exponent cua multiplier
	srl	$s4, $s2, 23		#Bo 23 bit cuoi
	andi	$s4, $s4, 0x000000FF	#Bo 1 bit dau de lay 8 bit exponent
	
	
	 #Lay cac bit mantissa cua multiplicand và multiplier = bit_1 + 23-bit exponent
	 #Thuc hien lay 23-bit exponent cua multiplicand
	andi	$s5, $s1, 0x007FFFFF	#Bo 9-bit dau (sign_exponent)
	ori	$s5, 0x800000		#Them 1bit de tao phan dinh tri(matissa 24-bit)
	 #Thuc hien lay 8-bit exponent cua multiplier
	andi	$s6, $s2, 0x007FFFFF	#Bo 9-bit dau (sign_exponent)
	ori	$s6, 0x800000		#Them 1bit de tao phan dinh tri(matissa 24-bit)
	
	
	#Lay 1 bit sign cua multiplicand và multiplier
	andi	$s1, $s1, 0x80000000	#bit sign cua multiplicand_bit dau tien, 31-bit còn l?i = 0
	andi	$s2, $s2, 0x80000000	#bit sign cua multiplier_bit dau tien, 31-bit còn l?i = 0


	#Tinh toan ket qua
	 #sign_result = sign_cand xor sign_er
	 xor	$s1, $s1, $s2
	 
	 #exponent_result = exponent_cand + exponent_er - 127
	 add	$s3, $s3, $s4		#exponent_result = exponent_cand + exponent_er	
	 addi	$s4, $zero, 127		#s4 = 127
	 sub	$s3, $s3, $s4		#exponent_result = exponent_result - 127
	 #Nhan dinh tri(mantissa) cua multiplicand và multiplier
	 jal	Multiplefloat_Algorithms
	 
	 #Ghep sign_exponent_fraction
	 sll	$s3, $s3, 23		#Dich 8-bit exp(s3) sang trai 23-bit 
	 or	$s1, $s1, $s3		#sign_exponent: Dua exp vao 8-bit tiep theo sau bit sign
	 or	$s1, $s1, $s5		#sign_exponent_fraction: Dua fraction vao 23-bit sau exp
	 
	 #Luu ket qua vao result
	 sw	$s1, result
	 
#Xuat ket qua (syscall)
	#In thua so thu 1 ra man hinh
	lwc1	$f12, multiplicand	
	addi	$v0, $zero, 2
	syscall
	#In dau nhan ra man hinh
	la	$a0, daunhan
	addi	$v0, $zero, 4
	syscall
	#In thua so thu 2 ra man hinh
	lwc1	$f12, multiplier
	addi	$v0, $zero, 2
	syscall
	#In thua dau bang ra man hinh
	la	$a0, daubang
	addi	$v0, $zero, 4
	syscall
	#In tich ra man hinh
	lwc1 	$f12, result		#Dua ket qua vao thanh ghi so thuc
	addi	$v0, $zero, 2
	syscall
#ket thuc chuong trinh (syscall)
Kthuc: addi $v0, $zero, 10
syscall 
# -------------------------------	
# Cac chuong trinh khac
# -------------------------------
Multiplefloat_Algorithms:
	 #Nhan hai phan dinh tri
	mult 	$s5, $s6		#Nhan phan dinh tri 	
	mfhi	$s5			#Chua 16-bit ho?c 15-bit cao cua phep nhan hai dinh tri
	mflo	$s6			#Chua 32-bit thap
Check:	
	#So sanh so bit trong s5
	addi	$s0, $zero, 32768	#s0: 32768 la so 16-bit nho nhat
	sub	$s0, $s5, $s0		#Tru dinh tri cho s0 -> gan s0
	bgez	$s0, Dieuchinh		#Neu ket qua s0 >= 0 tuc la ket qua 48-bit can duoc chuan hoa
	#s0 < 0 nên ket qua 47-bit_chuan
	sll	$s5, $s5, 9		#s5: 15-bit can tao ra 24-bit bang cach dich trai 9-bit
	andi	$s6, $s6, 0xFF800000	#Vo hieu hoa 23-bit cuoi cua s6
	srl	$s6, $s6, 23		#Lay 9-bit dau bang cach dich phai 23-bit
	or	$s5, $s5, $s6		#Ghep voi 15-bit dau duoc 24-bit 
	 #Kiem tra tran cho exponent 8-bit 
	addi	$s0, $zero, 256		#s0: 256 la so 9-bit nho nhat
	sub	$s0, $s3, $s0 		#Tru so bit exp cho 256
	#So sanh neu (s0 >= s3) -> (s0 >= 9 bit) -> tran bit
	bgez	$s0, overflow		
	 #s0 < s3 -> Loai bo bit 1 o dau, lay 23-bit fraction
	andi	$s5, 0x007FFFFF		
	jr	$ra
Dieuchinh: 
	#Thuc hien dieu chinh bang cach dich phai dinh tri va tang exponent 1 don vi
	andi	$a0, $s5, 0x00000001	#Luu bit cuoi cua s5(16-bit cao dinh tri) vao a0	
	sll	$a0, $a0, 31		#Dich trai a0 31 lan de dua bit cuoi vua luu len bit dau 
	srl	$s5, $s5, 1		#Dich phai s5 1 bit theo quy tac dieu chinh
	srl	$s6, $s6, 1		#Dich phai s6 theo 1 bit de dong nhat dinh tri
	or	$s6, $s6, $a0		#Cong 1 bit cuoi da bi loai bo do dich phai 1-bit s5 vao s6 de tao chuoi lien tiep
	addi	$s3, $s3, 1		#Theo quy tac dieu chinh tang s3 1 don vi
	j	Check			#Nhay den dieu kien ban dau de kiem tra lai
overflow:
	#Exponent vuot qua 8-bit -> bao loi -> Ket thuc
	la	$a0, exp_err		
	addi	$v0, $zero, 4
	syscall
	j	Kthuc
