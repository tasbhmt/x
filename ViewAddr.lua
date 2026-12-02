
-- We can write to any address, $d8 - $1d7

-- Writes Yoshi's Y low byte to $00d8 + (Yoshi's X low byte + dirmod & 0xFF)
-- Writes 0 to $15d0 + (Yoshi's X low byte + dirmod & 0xFF)


local function find_yoshi() 
    for slot = 0, 11 do 
        local id = memory.readbyte(0x009e+slot)
        local status = memory.readbyte(0x14c8+slot)
        if id == 0x35 and status ~= 0 then
            return slot 
        end
    end 
end 

local function get()
    local slot = find_yoshi()
    if slot == nil then return {} end 

    local dir = memory.readbyte(0x157c+slot) 
    local x=memory.readbyte(0xe4+slot)
    local y=memory.readbyte(0xd8+slot)
    local hi=memory.readbyte(0x14d4+slot)
    local dirmod=0x10
    if dir==1 then 
        dirmod=0xf0
    end 

    local mod=(x+dirmod)&0xFF
    local m1=0xd8+mod
    local m2=0x15d0+mod
    return {
        {["addr"]= 0x14e0+mod, ["value"]=0}, -- FIXME
        {["addr"]=0x14d4+mod, ["value"]=hi},
        {["addr"]= 0xd8+mod, ["value"]= y},
        {["addr"]= 0xc2+mod, ["value"]= 0},
        {["addr"]= 0x15d0+mod, ["value"]= 0},
        {["addr"]= 0x1626+mod, ["value"]= 0},
    }
end 

-- sta  $14e0,y   [811506]   A:f101 X:0000 Y:0026
-- lda  $d8,x     [0000d8]   A:f101 X:0000 Y:0026
-- sta  $00d8,y   [8100fe]   A:f120 X:0000 Y:0026
-- lda  $14d4,x   [8114d4]   A:f120 X:0000 Y:0026
-- sta  $14d4,y   [8114fa]   A:f101 X:0000 Y:0026
-- lda  #$00                 A:f101 X:0000 Y:0026
-- sta  $00c2,y   [8100e8]   A:f100 X:0000 Y:0026
-- sta  $15d0,y   [8115f6]   A:f100 X:0000 Y:0026
-- sta  $1626,y   [81164c]   A:f100 X:0000 Y:0026
-- lda  $18dc     [8118dc]   A:f100 X:0000 Y:0026
-- cmp  #$01                 A:f100 X:0000 Y:0026
-- lda  #$0a                 A:f100 X:0000 Y:0026
-- bcc  $f234     [81f234]   A:f10a X:0000 Y:0026
-- sta  $14c8,y   [8114ee]   A:f10a X:0000 Y:0026
-- phx                       A:f10a X:0000 Y:0026
-- lda  $157c,x   [81157c]   A:f10a X:0000 Y:0026
-- sta  $157c,y   [8115a2]   A:f101 X:0000 Y:0026
-- tax                       A:f101 X:0000 Y:0026
-- bcc  $f243     [81f243]   A:f101 X:0001 Y:0026
-- lda  $f301,x   [81f302]   A:f101 X:0001 Y:0026
-- sta  $00b6,y   [8100dc]   A:f1d0 X:0001 Y:0026
-- lda  #$00                 A:f1d0 X:0001 Y:0026
-- sta  $00aa,y   [8100d0]   A:f100 X:0001 Y:0026
-- plx                       A:f100 X:0001 Y:0026
-- lda  #$10                 A:f100 X:0000 Y:0026
-- sta  $1558,x   [811558]   A:f110 X:0000 Y:0026
-- lda  #$03                 A:f110 X:0000 Y:0026
-- sta  $1594,x   [811594]   A:f103 X:0000 Y:0026
-- lda  #$ff                 A:f103 X:0000 Y:0026
-- sta  $160e,x   [81160e]   A:f1ff X:0000 Y:0026
-- lda  $009e,y   [8100c4]   A:f1ff X:0000 Y:0026
-- cmp  #$0d                 A:f100 X:0000 Y:0026
-- bcs  $f2df     [81f2df]   A:f100 X:0000 Y:0026
-- lda  $187b,y   [8118a1]   A:f100 X:0000 Y:0026
-- bne  $f27c     [81f27c]   A:f100 X:0000 Y:0026
-- lda  $15f6,y   [81161c]   A:f100 X:0000 Y:0026
-- and  #$0e                 A:f108 X:0000 Y:0026
-- cmp  #$08                 A:f108 X:0000 Y:0026
-- beq  $f27c     [81f27c]   A:f108 X:0000 Y:0026
-- phx                       A:f108 X:0000 Y:0026
-- tyx                       A:f108 X:0000 Y:0026
-- stz  $14c8,x   [8114ee]   A:f108 X:0026 Y:0026
-- lda  #$02                 A:f108 X:0026 Y:0026
-- sta  $00       [000000]   A:f102 X:0026 Y:0026
-- jsr  $f295     [81f295]   A:f102 X:0026 Y:0026
-- jsr  $8eef     [818eef]   A:f102 X:0026 Y:0026
-- ldy  #$07                 A:f102 X:0026 Y:0026

while true do
    -- local dir = memory.readbyte(0x157c) 
    -- local x=memory.readbyte(0xe4)
    -- local y=memory.readbyte(0xd8)
    -- local dirmod=0x10
    -- if dir==1 then 
    --     dirmod=0xf0
    -- end 

    -- local mod=(x+dirmod)&0xFF
    -- local m1=0xd8+mod
    -- local m2=0x15d0+mod
    -- gui.text(100, 100, string.format("Write 0x%X to 0x%X", y, m1))
    -- gui.text(100, 116, string.format("Write [something] to 0x%X", m2))
    local v=get()
    for key, value in pairs(v) do 
        gui.text(100, 100+key*16, string.format("0x%04X => %02X", value.addr, value.value))--print(key, value) 
    end 
    emu.frameadvance()
end 

-- 81f1fc:  lda  $e4,x     [0000e4]   ; Load Yoshi's X position (low byte) 
-- 81f1fe:  clc                       
-- 81f1ff:  adc  $f305,y   [81f306]   ; Table [0x10, 0xF0] indexed by Yoshi's direction 
-- 81f202:  ply                       ; Pop 0xFF from stack into Y                
-- 81f203:  sta  $00e4,y   [8101e3]