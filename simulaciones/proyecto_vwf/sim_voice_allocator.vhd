----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: voice_allocator.vhd
-- Descripción:
-- Asignador secuencial de polifonía de hasta 3 voces. Recibe un vector de 12 
-- notas y distribuye las notas activas entre tres voces independientes, 
-- conservando su asignación mientras las teclas correspondientes permanezcan 
-- presionadas.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sim_voice_allocator is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		note_vec	: in STD_LOGIC_VECTOR(11 downto 0);	-- Vector de notas activas desde el MUX

		note_v1		: out STD_LOGIC_VECTOR(11 downto 0);	-- Nota asignada a la Voz 1
		note_v2		: out STD_LOGIC_VECTOR(11 downto 0);	-- Nota asignada a la Voz 2
		note_v3		: out STD_LOGIC_VECTOR(11 downto 0)		-- Nota asignada a la Voz 3
	);
end sim_voice_allocator;

architecture Behavioral of sim_voice_allocator is

	-- 1. Constante para representar una voz libre
	constant ZERO_NOTE : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');

	-- 2. Registros de asignación de cada voz
	signal voice_1_reg : STD_LOGIC_VECTOR(11 downto 0) := ZERO_NOTE;
	signal voice_2_reg : STD_LOGIC_VECTOR(11 downto 0) := ZERO_NOTE;
	signal voice_3_reg : STD_LOGIC_VECTOR(11 downto 0) := ZERO_NOTE;

begin

	-- 3. Asignación de las notas a las tres voces
	process(clk, rst)

		variable v1			: STD_LOGIC_VECTOR(11 downto 0);
		variable v2			: STD_LOGIC_VECTOR(11 downto 0);
		variable v3			: STD_LOGIC_VECTOR(11 downto 0);
		variable assigned	: STD_LOGIC_VECTOR(11 downto 0);

	begin
		if rst = '0' then
			voice_1_reg <= ZERO_NOTE;
			voice_2_reg <= ZERO_NOTE;
			voice_3_reg <= ZERO_NOTE;

		elsif rising_edge(clk) then

			-- Recuperar las asignaciones actuales
			v1 := voice_1_reg;
			v2 := voice_2_reg;
			v3 := voice_3_reg;

			-- Liberar las voces cuyas notas ya no están presionadas
			if (v1 /= ZERO_NOTE) and ((v1 and note_vec) /= v1) then
				v1 := ZERO_NOTE;
			end if;

			if (v2 /= ZERO_NOTE) and ((v2 and note_vec) /= v2) then
				v2 := ZERO_NOTE;
			end if;

			if (v3 /= ZERO_NOTE) and ((v3 and note_vec) /= v3) then
				v3 := ZERO_NOTE;
			end if;

			-- Identificar las notas que ya están asignadas
			assigned := v1 or v2 or v3;

			-- Asignar las notas nuevas a las primeras voces disponibles
			for i in 0 to 11 loop

				if note_vec(i) = '1' and assigned(i) = '0' then

					if v1 = ZERO_NOTE then
						v1(i) := '1';

					elsif v2 = ZERO_NOTE then
						v2(i) := '1';

					elsif v3 = ZERO_NOTE then
						v3(i) := '1';

					end if;

					-- Registrar la nota como asignada
					assigned(i) := '1';

				end if;
			end loop;

			-- Actualizar los registros de las tres voces
			voice_1_reg <= v1;
			voice_2_reg <= v2;
			voice_3_reg <= v3;

		end if;
	end process;

	-- 4. Conexión de los registros con las salidas
	note_v1 <= voice_1_reg;
	note_v2 <= voice_2_reg;
	note_v3 <= voice_3_reg;

end Behavioral;