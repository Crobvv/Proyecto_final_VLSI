----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: volume_control.vhd
-- Descripción:
-- Control digital maestro de volumen independiente. Proporciona 4 niveles
-- de atenuación de amplitud (100%, 75%, 50%, 25%) y función de silencio (Mute).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity volume_control is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		btn_vol_up	: in STD_LOGIC;						-- Pulso filtrado: incrementar volumen
		btn_vol_dn	: in STD_LOGIC;						-- Pulso filtrado: decrementar volumen
		btn_mute	: in STD_LOGIC;						-- Pulso filtrado: alternar silencio (Toggle Mute)

		mix_audio	: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio mezclada (desde audio_mixer)

		base_audio	: out STD_LOGIC_VECTOR(7 downto 0)	-- Muestra de audio escalada en volumen
	);
end volume_control;

architecture Behavioral of volume_control is

	-- 1. Señales internas de control de volumen
	-- Nivel de volumen (0: 25%, 1: 50%, 2: 75%, 3: 100%)
	signal vol_level : integer range 0 to 3 := 3;

	-- Bandera de silencio (Mute)
	signal mute_reg : STD_LOGIC := '0';

	-- Factor de atenuación y producto del escalado
	signal vol_factor : unsigned(7 downto 0);
	signal scaled_audio : signed(17 downto 0) := (others => '0');

begin

	-- 2. Actualización síncrona del nivel de volumen y estado de Mute
	process(clk, rst)
	begin
		if rst = '0' then
			vol_level <= 3;				-- Nivel por defecto al 100%
			mute_reg <= '0';

		elsif rising_edge(clk) then

			-- Conmutación de Mute (Toggle)
			if btn_mute = '1' then
				mute_reg <= not mute_reg;
			end if;

			-- Subir / bajar volumen dentro del rango [0, 3]
			if btn_vol_up = '1' and vol_level < 3 then
				vol_level <= vol_level + 1;

			elsif btn_vol_dn = '1' and vol_level > 0 then
				vol_level <= vol_level - 1;
			end if;

		end if;
	end process;

	-- 3. Decodificación combinacional del factor de escalado de volumen
	with vol_level select
		vol_factor <= to_unsigned(64, 8) when 0,		-- Aproximadamente 25%
					  to_unsigned(128, 8) when 1,			-- Aproximadamente 50%
					  to_unsigned(192, 8) when 2,			-- Aproximadamente 75%
					  to_unsigned(255, 8) when others;	-- 100%

	-- 4. Aplicación síncrona del volumen maestro centrado en 128
	process(clk)
		variable centered_audio : signed(8 downto 0);
		variable factor_signed : signed(8 downto 0);
		variable scaled_sample : signed(8 downto 0);
		variable output_sample : signed(8 downto 0);

	begin
		if rising_edge(clk) then

			-- Aplicar silencio digital (punto medio)
			if mute_reg = '1' then
				base_audio <= std_logic_vector(to_unsigned(128, 8));

			else

				-- Centrar la señal mezclada alrededor de cero
				centered_audio := signed('0' & mix_audio) - to_signed(128, 9);

				-- Convertir el factor de volumen a formato con signo
				factor_signed := signed('0' & vol_factor);

				-- Escalar la amplitud de la señal
				scaled_audio <= centered_audio * factor_signed;

				-- Dividir entre 256 y regresar al punto medio
				-- Formato offset-binary (128 representa silencio)
				scaled_sample := resize(shift_right(scaled_audio, 8), 9);
				output_sample := scaled_sample + to_signed(128, 9);

				base_audio <= std_logic_vector(output_sample(7 downto 0));
				
			end if;
		end if;
	end process;

end Behavioral;