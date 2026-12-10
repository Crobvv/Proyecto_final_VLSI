----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: pwm_dac.vhd
-- Descripción:
-- Modulador por Ancho de Pulso (PWM) de 8 bits actuando como DAC Digital.
-- Convierte la muestra digital de audio de 8 bits en una señal de 1 bit a ~195 kHz,
-- lista para filtrado analógico Pasa-Bajas RC y amplificación con PAM8403.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_dac is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		base_audio	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio de 8 bits (desde volume_control)

		pwm_out		: out STD_LOGIC						-- Salida física PWM de 1 bit hacia pin de la FPGA
	);
end pwm_dac;

architecture Behavioral of pwm_dac is

	-- 1. Contador libre de 8 bits para generar la rampa PWM
	-- Rango de conteo: 0 a 255
	signal pwm_cnt : unsigned(7 downto 0) := (others => '0');

begin

	-- 2. Generación síncrona de rampa y comparación registrada
	-- La salida registrada evita cambios asíncronos y reduce glitches
	process(clk, rst)
	begin
		if rst = '0' then
			pwm_cnt <= (others => '0');
			pwm_out <= '0';

		elsif rising_edge(clk) then

			-- Incrementar el contador PWM
			pwm_cnt <= pwm_cnt + 1;

			-- Comparar el contador con la muestra de audio
			if pwm_cnt < unsigned(base_audio) then
				pwm_out <= '1';
			else
				pwm_out <= '0';
			end if;

		end if;
	end process;

end Behavioral;