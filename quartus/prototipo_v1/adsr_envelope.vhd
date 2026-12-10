library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity adsr_envelope is
    Port (
        clk        : in  STD_LOGIC;
        key_valid  : in  STD_LOGIC;
		  wave_out   : in  STD_LOGIC_VECTOR (11 downto 0);
		  key_code	 : in  STD_LOGIC_VECTOR (5 downto 0);
		  en_cfg		 : in  STD_LOGIC;
        adsr_audio : out STD_LOGIC_VECTOR (11 downto 0)
    );
end adsr_envelope;

architecture Behavioral of adsr_envelope is

	begin

end Behavioral;