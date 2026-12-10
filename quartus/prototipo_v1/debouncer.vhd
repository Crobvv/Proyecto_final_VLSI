library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity debouncer is
    Port (
        clk       : in  STD_LOGIC;
        key_raw   : in  STD_LOGIC_VECTOR (5 downto 0);
        key_code  : out STD_LOGIC_VECTOR (5 downto 0);
        key_valid : out STD_LOGIC
    );
end debouncer;

architecture Behavioral of debouncer is

	begin

end Behavioral;