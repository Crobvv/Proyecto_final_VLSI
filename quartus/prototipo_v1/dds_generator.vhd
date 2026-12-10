library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity dds_generator is
    Port (
        clk         : in  STD_LOGIC;
        active_code : in  STD_LOGIC_VECTOR (5 downto 0);
        phase_out   : out STD_LOGIC_VECTOR (31 downto 0) -- Acumulador de fase de 32 bits
    );
end dds_generator;

architecture Behavioral of dds_generator is

	begin

end Behavioral;