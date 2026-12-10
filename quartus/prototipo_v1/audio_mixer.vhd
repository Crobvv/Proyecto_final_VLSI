library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity audio_mixer is
    Port (
        base_audio : in  STD_LOGIC_VECTOR (11 downto 0);
        metro_tick : in  STD_LOGIC_VECTOR (11 downto 0);
        mix_audio  : out STD_LOGIC_VECTOR (11 downto 0)
    );
end audio_mixer;

architecture Behavioral of audio_mixer is

	begin
	
end Behavioral;