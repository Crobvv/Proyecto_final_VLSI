----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación / Eléctrica Electrónica
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: dds_generator.vhd
-- Descripción:
-- Generador de Síntesis Digital Directa (DDS) mediante acumulador de fase de
-- 32 bits. Traduce el vector de 12 notas cromáticas (D4 a Si4) a palabras de
-- sintonía de frecuencia y sintetiza las muestras de audio de 8 bits usando una
-- tabla ROM senoidal de 256 muestras.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sim_dds_generator is
	Port (
		clk      : in  STD_LOGIC;                     -- Reloj principal de 50 MHz
		rst      : in  STD_LOGIC;                     -- Reset asíncrono activo en bajo
		note_vec : in  STD_LOGIC_VECTOR(11 downto 0); -- Vector one-hot de notas (Do4..Si4)
		wave_out : out STD_LOGIC_VECTOR(7 downto 0)   -- Muestra de audio sin signo (centro en 128)
	);
end sim_dds_generator;

architecture Behavioral of sim_dds_generator is

	-- Acumulador de fase de 32 bits
	signal phase_acc : unsigned(31 downto 0) := (others => '0');

	-- Palabra de sintonía de frecuencia: FTW = round(f_out * 2^32 / 50 MHz)
	signal freq_word : unsigned(31 downto 0);

	-- Índice de lectura: 8 bits más significativos del acumulador de fase
	signal phase_msb : integer range 0 to 255;

	-- Tabla ROM de onda senoidal (256 muestras precalculadas de 8 bits)
	type rom_array is array (0 to 255) of integer range 0 to 255;

	constant SINE_ROM : rom_array := (
		128,131,134,137,140,143,146,149,152,155,158,162,165,167,170,173,
		176,179,182,185,188,190,193,196,198,201,203,206,208,211,213,215,
		218,220,222,224,226,228,230,232,234,235,237,238,240,241,243,244,
		245,246,248,249,250,250,251,252,253,253,254,254,254,255,255,255,
		255,255,255,255,254,254,254,253,253,252,251,250,250,249,248,246,
		245,244,243,241,240,238,237,235,234,232,230,228,226,224,222,220,
		218,215,213,211,208,206,203,201,198,196,193,190,188,185,182,179,
		176,173,170,167,165,162,158,155,152,149,146,143,140,137,134,131,
		128,124,121,118,115,112,109,106,103,100, 97, 93, 90, 88, 85, 82,
		79, 76, 73, 70, 67, 65, 62, 59, 57, 54, 52, 49, 47, 44, 42, 40,
		37, 35, 33, 31, 29, 27, 25, 23, 21, 20, 18, 17, 15, 14, 12, 11,
		10, 9, 7, 6, 5, 5, 4, 3, 2, 2, 1, 1, 1, 0, 0, 0,
		0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 5, 6, 7, 9,
		10, 11, 12, 14, 15, 17, 18, 20, 21, 23, 25, 27, 29, 31, 33, 35,
		37, 40, 42, 44, 47, 49, 52, 54, 57, 59, 62, 65, 67, 70, 73, 76,
		79, 82, 85, 88, 90, 93, 97,100,103,106,109,112,115,118,121,124
	);

begin

	-- 1. DECODIFICADOR DE FRECUENCIA
	-- Convierte el vector one-hot de entrada en la palabra de frecuencia.
	process(note_vec)
	begin
		case note_vec is
			when "000000000001" =>
				freq_word <= to_unsigned(22474, 32); -- Do4 (261.63 Hz)

			when "000000000010" =>
				freq_word <= to_unsigned(23810, 32); -- Do#4 (277.18 Hz)

			when "000000000100" =>
				freq_word <= to_unsigned(25225, 32); -- Re4 (293.66 Hz)

			when "000000001000" =>
				freq_word <= to_unsigned(26726, 32); -- Re#4 (311.13 Hz)

			when "000000010000" =>
				freq_word <= to_unsigned(28315, 32); -- Mi4 (329.63 Hz)

			when "000000100000" =>
				freq_word <= to_unsigned(29998, 32); -- Fa4 (349.23 Hz)

			when "000001000000" =>
				freq_word <= to_unsigned(31782, 32); -- Fa#4 (369.99 Hz)

			when "000010000000" =>
				freq_word <= to_unsigned(33673, 32); -- Sol4 (392.00 Hz)

			when "000100000000" =>
				freq_word <= to_unsigned(35674, 32); -- Sol#4 (415.30 Hz)

			when "001000000000" =>
				freq_word <= to_unsigned(37796, 32); -- La4 (440.00 Hz)

			when "010000000000" =>
				freq_word <= to_unsigned(40043, 32); -- La#4 (466.16 Hz)

			when "100000000000" =>
				freq_word <= to_unsigned(42424, 32); -- Si4 (493.88 Hz)

			when others =>
				freq_word <= (others => '0'); -- Silencio (sin tecla o múltiples teclas)

		end case;
	end process;

	-- 2. ACUMULADOR DE FASE SÍNCRONO
	-- Incrementa la fase en cada flanco de subida del reloj según la palabra de frecuencia.
	process(clk, rst)
	begin
		if rst = '0' then
			phase_acc <= (others => '0');

		elsif rising_edge(clk) then
			if freq_word /= 0 then
				phase_acc <= phase_acc + freq_word;
			else
				phase_acc <= (others => '0');
			end if;
		end if;
	end process;

	-- 3. LECTURA DE LA MUESTRA DE LA ROM
	-- Utiliza los 8 bits más significativos del acumulador como índice de la tabla senoidal.
	phase_msb <= to_integer(phase_acc(31 downto 24));

	wave_out <= std_logic_vector(to_unsigned(SINE_ROM(phase_msb), 8));

	-- 3B. Opción alternativa: Onda Triangular continua (0 a 255)
	-- (Descomenta estas 3 líneas para probarla)
-- wave_out <= std_logic_vector(to_unsigned(128, 8)) when freq_word = 0 else
--             std_logic_vector(phase_acc(30 downto 23)) when phase_acc(31) = '0' else
--             std_logic_vector(not phase_acc(30 downto 23));

end Behavioral;