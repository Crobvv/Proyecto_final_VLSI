library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bram_sequencer is
    Port (
        clk      : in  STD_LOGIC;
        en_rec   : in  STD_LOGIC;
        en_play  : in  STD_LOGIC;
        key_code : in  STD_LOGIC_VECTOR (5 downto 0);
        seq_code : out STD_LOGIC_VECTOR (5 downto 0);
        full     : out STD_LOGIC;
        end_seq  : out STD_LOGIC
    );
end bram_sequencer;

architecture Behavioral of bram_sequencer is

	begin

end Behavioral;