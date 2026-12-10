library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity keypad_scanner is
    Port (
        clk      : in  STD_LOGIC;
        cols_in  : in  STD_LOGIC_VECTOR (8 downto 0); 
        rows_out : out STD_LOGIC_VECTOR (3 downto 0); 
        key_raw  : out STD_LOGIC_VECTOR (5 downto 0)  
    );
end keypad_scanner;

architecture Behavioral of keypad_scanner is

	begin

end Behavioral;