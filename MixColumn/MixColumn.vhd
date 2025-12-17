library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MixColumns is
    Port (
        E0, E1, E2, E3 : in  std_logic_vector(7 downto 0);
        S0, S1, S2, S3 : out std_logic_vector(7 downto 0)
    );
end MixColumns;

architecture Behavioral of MixColumns is

    -- Component declaration for xtime
    component xtime is
        Port (
            din  : in  std_logic_vector(7 downto 0);
            dout : out std_logic_vector(7 downto 0)
        );
    end component;

    -- Signals for xtime inputs
    signal xt_in0, xt_in1, xt_in2, xt_in3 : std_logic_vector(7 downto 0);
    -- Signals for xtime outputs
    signal xt0, xt1, xt2, xt3 : std_logic_vector(7 downto 0);

begin
    -- Compute XORs first (as separate signals)
    xt_in0 <= E0 xor E1;
    xt_in1 <= E1 xor E2;
    xt_in2 <= E2 xor E3;
    xt_in3 <= E3 xor E0;

    -- Instantiate xtime for each calculation
    XT0_INST : xtime port map(
        din  => xt_in0,
        dout => xt0
    );

    XT1_INST : xtime port map(
        din  => xt_in1,
        dout => xt1
    );

    XT2_INST : xtime port map(
        din  => xt_in2,
        dout => xt2
    );

    XT3_INST : xtime port map(
        din  => xt_in3,
        dout => xt3
    );

    
    S0 <= xt0 xor E1 xor E2 xor E3;
    S1 <= xt1 xor E2 xor E3 xor E0;
    S2 <= xt2 xor E3 xor E0 xor E1;
    S3 <= xt3 xor E0 xor E1 xor E2;

end Behavioral;
