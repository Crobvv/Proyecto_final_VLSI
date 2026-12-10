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
        clk         : in  STD_LOGIC;                     -- Reloj principal de 50 MHz
        rst         : in  STD_LOGIC;                     -- Reset asíncrono
        btn_vol_up  : in  STD_LOGIC;                     -- Pulso filtrado: Incrementar volumen
        btn_vol_dn  : in  STD_LOGIC;                     -- Pulso filtrado: Decrementar volumen
        btn_mute    : in  STD_LOGIC;                     -- Pulso filtrado: Alternar Silencio (Toggle Mute)
        mix_audio  : in  STD_LOGIC_VECTOR(7 downto 0);   -- Muestra de audio modulada (desde ADSR)
        base_audio  : out STD_LOGIC_VECTOR(7 downto 0)    -- Muestra de audio escalada en volumen
    );
end volume_control;

architecture Behavioral of volume_control is

    -- Nivel de volumen (0: 25%, 1: 50%, 2: 75%, 3: 100%)
    signal vol_level : integer range 0 to 3 := 3;

    -- Registro de bandera de Silencio (Mute)
    signal mute_reg : std_logic := '0';

    -- Producto del escalado (8 bits audio * 8 bits factor = 16 bits)
    signal scaled_audio : signed(17 downto 0) := (others => '0');

    signal vol_factor : unsigned(7 downto 0) := to_unsigned(255, 8);

begin

    -- 1. Proceso de actualización del nivel y estado de Mute
    process(clk, rst)
    begin
        if rst = '0' then
            vol_level <= 3; -- Nivel por defecto al 100%
            mute_reg <= '0';

        elsif rising_edge(clk) then

            -- Conmutación de Mute (Toggle)
            if btn_mute = '1' then
                mute_reg <= not mute_reg;
            end if;

            -- Subir / Bajar volumen
            if btn_vol_up = '1' and vol_level < 3 then
                vol_level <= vol_level + 1;

            elsif btn_vol_dn = '1' and vol_level > 0 then
                vol_level <= vol_level - 1;
            end if;

        end if;
    end process;

    -- 2. Decodificación del factor de escalado de volumen
    process(vol_level)
    begin
        case vol_level is
            when 0 =>
                vol_factor <= to_unsigned(64, 8);  -- ~25% de volumen

            when 1 =>
                vol_factor <= to_unsigned(128, 8); -- ~50% de volumen

            when 2 =>
                vol_factor <= to_unsigned(192, 8); -- ~75% de volumen

            when 3 =>
                vol_factor <= to_unsigned(255, 8); -- 100% de volumen

            when others =>
                vol_factor <= to_unsigned(255, 8);
        end case;
    end process;

    -- 3. Aplicación del volumen maestro centrado en 128
	 process(clk)
		  variable centered_audio : signed(8 downto 0);
		  variable factor_signed   : signed(8 downto 0);
		  variable scaled_sample   : signed(8 downto 0);
		  variable output_sample   : signed(8 downto 0);
	 begin
		  if rising_edge(clk) then
 
			   if mute_reg = '1' then

					 -- Silencio digital
					 base_audio <= std_logic_vector(to_unsigned(128, 8));

			   else

					 -- Centrar la señal mezclada
					 centered_audio :=
						  signed('0' & mix_audio) - to_signed(128, 9);

					 factor_signed :=
						  signed('0' & std_logic_vector(vol_factor));

					 -- Escalar la amplitud
					 scaled_audio <= centered_audio * factor_signed;

					 scaled_sample :=
						  resize(shift_right(scaled_audio, 8), 9);

					 -- Regresar al punto medio
					 output_sample := scaled_sample + to_signed(128, 9);

					 base_audio <= std_logic_vector(
						  resize(unsigned(output_sample), 8)
					 );

			   end if;
		  end if;
	 end process;

end Behavioral;