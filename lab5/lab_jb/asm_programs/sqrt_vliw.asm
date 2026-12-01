start:
csrrw x1, 0xf00, x0  # read from switch
addi x0, x0, 0


li x2, 0            # current guess
addi x0, x0, 0
lui x3, 0x1000
addi x0, x0, 0

## Move out of the loop and do once initially, now do it at the end to use up that no-op
add x6, x2, x3      # try = guess + step
addi x0, x0, 0

loop: 
## combine these two to remove two no ops
mul x4, x6, x6      # squaring try to see if it fits within input
mulhu x5, x6, x6    # upper part of square

## fill in the no op here with the add now at the end of the loop
bltu x5, x1, keep   # upper part less than input, it fits. Keep
add x6, x2, x3      # try = guess + step

bne x5, x1, half    # upper part larger, but not equal, half.
addi x0, x0, 0

## move the srli out of the half loop
bne x4, x0, half    # if equal, check lower half = 0. If not 0, half. 
srli x3, x3, 1      # multipy step by 0.5    

keep: 
addi x2, x6, 0      # try smaller than input
addi x0, x0, 0

half:
bne x3, x0, loop    # if not 0, keep going
addi x0, x0, 0

output:
lui x7, 0x18
addi x0, x0, 0
addi x7, x7, 0x6A0
addi x0, x0, 0
mul x4, x2, x7      #   lower part = guess * scale
addi x0, x0, 0
mulhu x5, x2, x7    #   also higher part
addi x0, x0, 0
srli x4, x4, 16     #   
addi x0, x0, 0
slli x5, x5, 16     #
addi x0, x0, 0
or x10, x5, x4      #  putting the guess into x10
addi x0, x0, 0
addi x11, x0, 0     #  set x11 to 0
addi x0, x0, 0

lui x12, 0x1999A
addi x0, x0, 0
addi x12, x12, -1638
addi x0, x0, 0
addi x13, x0, 10	   #divide amount	
addi x0, x0, 0

#digit 0
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 1
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 4         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 2
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 8         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 3
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 12         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 4
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 16        # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 5
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 20         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 6
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 24         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

#digit 7
mul   x14, x10, x12       # low half: fractional part of value / 10
addi x0, x0, 0
mulhu x15, x10, x12       # high half: quotient = value / 10
addi x0, x0, 0
mulhu x16, x14, x13       # high half: digit = value % 10
addi x0, x0, 0
slli  x16, x16, 28         # make room for one BCD digit
addi x0, x0, 0
or    x11, x11, x16       # append that digit
addi x0, x0, 0
addi  x10, x15, 0         # value = quotient
addi x0, x0, 0

csrrw x0, 0xf02, x11     #output to hex
addi x0, x0, 0
jal x0, start
addi x0, x0, 0
