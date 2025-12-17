library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity xtime is
    Port (
        din  : in  std_logic_vector(7 downto 0);
        dout : out std_logic_vector(7 downto 0)
    );
end xtime;

architecture Behavioral of xtime is
begin
    process(din)
        variable t : std_logic_vector(7 downto 0);
    begin
        if din(7) = '1' then
            
            t := std_logic_vector(shift_left(unsigned(din), 1) xor x"1B");
        else
            
            t := std_logic_vector(shift_left(unsigned(din), 1));
        end if;

        dout <= t;
    end process;
end Behavioral;