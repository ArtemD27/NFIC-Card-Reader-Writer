from machine import Pin, Timer,PWM
import time
from time import sleep

machine.freq(125_000_000)

def write_block(data, numblock):
    #Time unit = 48 us
    start_gap = b'\x00' * 5 #Empty start gap
    bit_1 = b'\x01' * 9 + b'\x00' * 3 # 9 on + 3 write gap  -> "1"
    bit_0 = b'\x01' * 4 + b'\x00' * 3 # 4 on + 3 write gap  -> "0"

    def add_bit(buf, b):
        buf.extend(bit_1 if b == 1 else bit_0)

    blk_timing = bytearray()

    # Write sequence
    blk_timing.extend(b'\x01' * 67) #settling time
    blk_timing.extend(start_gap) #start gap
    for b in (1, 0):   add_bit(blk_timing, b) # 2bit opcode 0b10
    add_bit(blk_timing, 0) # 1 lock bit = 0
    for b in data:     add_bit(blk_timing, b) # 32 data bits
    for b in numblock: add_bit(blk_timing, b) # 3-bit block address
    blk_timing.extend(b'\x01' * 250) # recovery

    # Initialization
    blk_timing.extend(start_gap)
    for b in (1, 0):   add_bit(blk_timing, b) # opcode 0b10
    blk_timing.extend(b'\x01' * 250) # ON period

    return blk_timing


ProgBlock_data = [0, 0, 0, 0, 0, 0, 0, 0,0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0]
blk_timing = write_block(ProgBlock_data, [0,0,0])
timing = bytearray()
timing.extend(blk_timing)
T_len = len(timing)

#Initialize PWM
pin_radio = Pin(20)
pwm_radio = PWM(pin_radio)
pwm_radio.freq(125000)
pwm_radio.duty_u16(32768)

counter = 1 #counter for entry in buffer
tim=Timer() #initialize timer

def tick(timer): # Timer function
    # callback function
    global counter
    tmp1 = timing[counter-1]
    tmp2 = timing[counter]
    counter = counter%(T_len-1)+1

    if tmp1!=tmp2:
        pwm_radio.duty_u16(tmp2<<15)

sleep(1)

tim.init(freq=20833,mode=Timer.PERIODIC,callback=tick,hard=True )

while(1):
    sleep(5)
    print('playing')