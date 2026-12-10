library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity wave_selector is
    Port (
        phase_out : in  STD_LOGIC_VECTOR (31 downto 0);
        sel_wave  : in  STD_LOGIC;
        wave_out  : out STD_LOGIC_VECTOR (11 downto 0) -- Resolución de audio propuesta (12 bits)
    );
end wave_selector;

architecture Behavioral of wave_selector is

	begin

end Behavioral;