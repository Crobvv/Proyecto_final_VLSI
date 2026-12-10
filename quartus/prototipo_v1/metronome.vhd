library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity metronome is
    Port (
        clk        : in  STD_LOGIC;
        en_metro   : in  STD_LOGIC;
        tempo      : in  STD_LOGIC_VECTOR (1 downto 0);
        metro_tick : out STD_LOGIC_VECTOR (11 downto 0) -- Coincide con bus de audio para poder mezclar
    );
end metronome;

architecture Behavioral of metronome is

	begin

end Behavioral;