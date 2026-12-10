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
-- Mezclador de audio digital síncrono para polifonía de 3 voces y metrónomo.
-- Centra las cuatro señales alrededor de cero, suma las tres voces y
-- normaliza su amplitud dividiendo entre tres. Posteriormente incorpora el 
-- metrónomo y aplica saturación digital al rango de salida de 8 bits (0 a 255).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sim_audio_mixer is
	Port (
		clk				: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst				: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		adsr_audio_1	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio de la Voz 1
		adsr_audio_2	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio de la Voz 2
		adsr_audio_3	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio de la Voz 3

		metro_audio		: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio del metrónomo

		mix_audio		: out STD_LOGIC_VECTOR(7 downto 0)	-- Muestra mezclada hacia volume_control / PWM
	);
end sim_audio_mixer;

architecture Behavioral of sim_audio_mixer is

begin

	-- 1. Mezclador de las tres voces y el metrónomo
	process(clk, rst)

		variable v1_centered	: signed(8 downto 0);
		variable v2_centered	: signed(8 downto 0);
		variable v3_centered	: signed(8 downto 0);
		variable metro_centered	: signed(8 downto 0);

		variable voices_sum		: signed(10 downto 0);
		variable voices_avg		: signed(10 downto 0);
		variable sum_audio		: signed(10 downto 0);
		variable offset_audio	: signed(10 downto 0);

	begin
		if rst = '0' then
			mix_audio <= std_logic_vector(to_unsigned(128, 8));	-- Silencio (punto medio)

		elsif rising_edge(clk) then

			-- Centrar las cuatro señales alrededor de cero (-128 a +127)
			v1_centered := signed('0' & adsr_audio_1) - to_signed(128, 9);
			v2_centered := signed('0' & adsr_audio_2) - to_signed(128, 9);
			v3_centered := signed('0' & adsr_audio_3) - to_signed(128, 9);

			metro_centered := signed('0' & metro_audio) - to_signed(128, 9);

			-- Sumar las tres voces en 11 bits con signo
			voices_sum := resize(v1_centered, 11) +
						  resize(v2_centered, 11) +
						  resize(v3_centered, 11);

			-- Normalizar la suma de voces dividiendo entre tres
			voices_avg := voices_sum / to_signed(3, 11);

			-- Incorporar el metrónomo a la mezcla
			sum_audio := voices_avg + resize(metro_centered, 11);

			-- Aplicar saturación al rango permitido de 8 bits
			if sum_audio > to_signed(127, 11) then
				mix_audio <= (others => '1');	-- Techo: 255

			elsif sum_audio < to_signed(-128, 11) then
				mix_audio <= (others => '0');	-- Piso: 0

			else
				-- Regresar al formato offset-binary
				offset_audio := sum_audio + to_signed(128, 11);

				mix_audio <= std_logic_vector(offset_audio(7 downto 0));

			end if;

		end if;
	end process;

end Behavioral;