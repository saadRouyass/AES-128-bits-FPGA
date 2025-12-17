library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


package AES_Types is
    subtype Byte is std_logic_vector(7 downto 0);
    type State_Array is array(0 to 3, 0 to 3) of Byte; -- 4x4 matrix
end package AES_Types;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.AES_Types.all;

entity InvShiftRows is
    Port (
        state_in  : in  State_Array;
        state_out : out State_Array
    );
end entity;

architecture Behavioral of InvShiftRows is
begin
    process(state_in)
    begin
        -- Row 0: no shift
        state_out(0,0) <= state_in(0,0);
        state_out(0,1) <= state_in(0,1);
        state_out(0,2) <= state_in(0,2);
        state_out(0,3) <= state_in(0,3);

        -- Row 1: shift right by 1
        state_out(1,0) <= state_in(1,3);
        state_out(1,1) <= state_in(1,0);
        state_out(1,2) <= state_in(1,1);
        state_out(1,3) <= state_in(1,2);

        -- Row 2: shift right by 2
        state_out(2,0) <= state_in(2,2);
        state_out(2,1) <= state_in(2,3);
        state_out(2,2) <= state_in(2,0);
        state_out(2,3) <= state_in(2,1);

        -- Row 3: shift right by 3 (same as shift left by 1)
        state_out(3,0) <= state_in(3,1);
        state_out(3,1) <= state_in(3,2);
        state_out(3,2) <= state_in(3,3);
        state_out(3,3) <= state_in(3,0);
    end process;
end architecture;
