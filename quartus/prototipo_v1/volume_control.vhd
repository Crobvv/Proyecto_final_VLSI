library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity volume_control is
    Port (
        adsr_audio : in  STD_LOGIC_VECTOR (11 downto 0);
        vol_level  : in  STD_LOGIC_VECTOR (2 downto 0);
        base_audio : out STD_LOGIC_VECTOR (11 downto 0)
    );
end volume_control;

architecture Behavioral of volume_control is

	begin

end Behavioral;