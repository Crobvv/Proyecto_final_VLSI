----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: audio_mixer.vhd
-- Descripción:
-- Mezclador de audio digital. Suma aritméticamente la señal del sintetizador
-- (proveniente de adsr_envelope) y la señal del metrónomo, aplicando satuación
-- digital al rango de 8 bits (0 a 255) para evitar desbordamiento y distorsión.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity audio_mixer is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		adsr_audio	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio del sintetizador
		metro_audio	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio del metrónomo

		mix_audio	: out STD_LOGIC_VECTOR(7 downto 0)	-- Muestra mezclada hacia control de volumen / PWM
	);
end audio_mixer;

architecture Behavioral of audio_mixer is

begin

	-- 1. Mezclador de señales de audio
	process(clk, rst)
		variable adsr_centered	: signed(8 downto 0);
		variable metro_centered	: signed(8 downto 0);
		variable sum_audio		: signed(9 downto 0);
		variable offset_audio	: signed(9 downto 0);

	begin
		if rst = '0' then
			mix_audio <= std_logic_vector(to_unsigned(128, 8));	-- Silencio (punto medio)

		elsif rising_edge(clk) then

			-- Centrar ambas señales alrededor de cero (-128 a +127)
			adsr_centered := signed('0' & adsr_audio) - to_signed(128, 9);
			metro_centered := signed('0' & metro_audio) - to_signed(128, 9);

			-- Sumar en 10 bits con signo para evitar desbordamiento intermedio
			sum_audio := resize(adsr_centered, 10) + resize(metro_centered, 10);

			-- Saturación y retorno directo a formato offset-binary (0 a 255)
			if sum_audio > to_signed(127, 10) then
				mix_audio <= (others => '1');	-- Techo: 255

			elsif sum_audio < to_signed(-128, 10) then
				mix_audio <= (others => '0');	-- Piso: 0

			else
				offset_audio := sum_audio + to_signed(128, 10);
				mix_audio <= std_logic_vector(offset_audio(7 downto 0));
			end if;

		end if;
	end process;

end Behavioral;
