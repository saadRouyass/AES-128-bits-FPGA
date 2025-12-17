library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.AES_Types.all;

entity tb_InvShiftRows is

end entity;

architecture Behavioral of tb_InvShiftRows is

    -- Component declaration
    component InvShiftRows
        Port (
            state_in  : in  State_Array;
            state_out : out State_Array
        );
    end component;

  
    signal state_in  : State_Array := (
        (x"00", x"01", x"02", x"03"),
        (x"10", x"11", x"12", x"13"),
        (x"20", x"21", x"22", x"23"),
        (x"30", x"31", x"32", x"33")
    );

    signal state_out : State_Array;

begin


    DUT: InvShiftRows
        port map(
            state_in  => state_in,
            state_out => state_out
        );




end architecture;
