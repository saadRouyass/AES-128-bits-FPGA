library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity InvMixColumn is
    Port (
        data_in  : in  STD_LOGIC_VECTOR (127 downto 0);
        data_out : out STD_LOGIC_VECTOR (127 downto 0)
    );
end InvMixColumn;

architecture Behavioral of InvMixColumn is

    
    type state_type is array (0 to 15) of std_logic_vector(7 downto 0);

    
    
    function xtime(b : std_logic_vector(7 downto 0)) return std_logic_vector is
        variable result : std_logic_vector(7 downto 0);
    begin
        if b(7) = '1' then
            result := (b(6 downto 0) & '0') xor x"1B";
        else
            result := b(6 downto 0) & '0';
        end if;
        return result;
    end function;

  
    function gf_mult(val : std_logic_vector(7 downto 0); factor : integer) return std_logic_vector is
        variable t2, t4, t8 : std_logic_vector(7 downto 0);
        variable result : std_logic_vector(7 downto 0);
    begin
      
        t2 := xtime(val);
        t4 := xtime(t2);
        t8 := xtime(t4);
        
      
        case factor is
            when 9  => result := t8 xor val;                -- 0x09 = 8 + 1
            when 11 => result := t8 xor t2 xor val;         -- 0x0B = 8 + 2 + 1
            when 13 => result := t8 xor t4 xor val;         -- 0x0D = 8 + 4 + 1
            when 14 => result := t8 xor t4 xor t2;          -- 0x0E = 8 + 4 + 2
            when others => result := (others => '0');
        end case;
        
        return result;
    end function;

begin

    process(data_in)
        variable s : state_type;      -- Input State
        variable s_out : state_type;  -- Output State
        variable col : integer;
        variable idx : integer;
    begin
        
        for i in 0 to 15 loop
            s(i) := data_in(127 - (8*i) downto 120 - (8*i));
        end loop;

        
        for c in 0 to 3 loop
            idx := c * 4; 
            
            -- Row 0: 0e*s0 ^ 0b*s1 ^ 0d*s2 ^ 09*s3
            s_out(idx) := gf_mult(s(idx), 14) xor gf_mult(s(idx+1), 11) xor 
                          gf_mult(s(idx+2), 13) xor gf_mult(s(idx+3),  9);
                          
            -- Row 1: 09*s0 ^ 0e*s1 ^ 0b*s2 ^ 0d*s3
            s_out(idx+1) := gf_mult(s(idx),  9) xor gf_mult(s(idx+1), 14) xor 
                            gf_mult(s(idx+2), 11) xor gf_mult(s(idx+3), 13);
                            
            -- Row 2: 0d*s0 ^ 09*s1 ^ 0e*s2 ^ 0b*s3
            s_out(idx+2) := gf_mult(s(idx), 13) xor gf_mult(s(idx+1),  9) xor 
                            gf_mult(s(idx+2), 14) xor gf_mult(s(idx+3), 11);
                            
            -- Row 3: 0b*s0 ^ 0d*s1 ^ 09*s2 ^ 0e*s3
            s_out(idx+3) := gf_mult(s(idx), 11) xor gf_mult(s(idx+1), 13) xor 
                            gf_mult(s(idx+2),  9) xor gf_mult(s(idx+3), 14);
        end loop;

        
        for i in 0 to 15 loop
            data_out(127 - (8*i) downto 120 - (8*i)) <= s_out(i);
        end loop;
        
    end process;

end Behavioral;