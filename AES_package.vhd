library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package AES_Package is
    -- 4x4 Matrix of Bytes
    type State_Array is array (0 to 3, 0 to 3) of std_logic_vector(7 downto 0);
end package AES_Package;