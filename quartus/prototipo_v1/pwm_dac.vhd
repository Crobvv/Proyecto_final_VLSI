library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pwm_dac is
    Port (
        clk       : in  STD_LOGIC;
        mix_audio : in  STD_LOGIC_VECTOR (11 downto 0);
        pwm_out   : out STD_LOGIC
    );
end pwm_dac;

architecture Behavioral of pwm_dac is

	begin

end Behavioral;