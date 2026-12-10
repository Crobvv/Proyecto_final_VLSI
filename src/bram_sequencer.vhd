----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
-- 
-- Módulo: bram_sequencer.vhd
-- Descripción:
-- Secuenciador de eventos musicales almacenados en memoria Block RAM.
-- Permite grabar y reproducir secuencias de 64 eventos y genera las banderas
-- de control "full" (memoria llena) y "end_seq" (fin de secuencia).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bram_sequencer is
    Port (
        clk      : in  STD_LOGIC;
        rst      : in  STD_LOGIC;
        rec_en   : in  STD_LOGIC;
        play_en  : in  STD_LOGIC;
        note_in  : in  STD_LOGIC_VECTOR(11 downto 0);
        note_out : out STD_LOGIC_VECTOR(11 downto 0);
        full     : out STD_LOGIC;
        end_seq  : out STD_LOGIC
    );
end bram_sequencer;

architecture Behavioral of bram_sequencer is

    -- Definición de la memoria RAM interna (64 palabras de 12 bits)
    type ram_type is array (0 to 63) of std_logic_vector(11 downto 0);
    signal ram : ram_type := (others => (others => '0'));

    -- Puntero de dirección (0 a 63)
    signal addr_ptr : integer range 0 to 63 := 0;

    -- Temporizador de paso (~10 Hz = 100 ms por paso a 50 MHz)
    constant TICK_LIMIT : integer := 5000000;
    signal tick_count : integer range 0 to TICK_LIMIT := 0;

    -- Registros para detección de flancos
    signal rec_en_prev  : std_logic := '0';
    signal play_en_prev : std_logic := '0';
	 
	 signal note_hold : std_logic_vector(11 downto 0) := (others => '0');
	 signal rec_len   : integer range 0 to 63 := 63;
	 
	 signal full_i : std_logic := '0'; -- copia interna legible de "full"

begin
	
	 full <= full_i;

    process(clk, rst)
    begin
        if rst = '0' then
            addr_ptr      <= 0;
            tick_count    <= 0;
            note_out      <= (others => '0');
            full_i        <= '0';
            end_seq       <= '0';
            rec_en_prev   <= '0';
            play_en_prev  <= '0';
            note_hold <= (others => '0'); rec_len <= 63;

        elsif rising_edge(clk) then

            rec_en_prev  <= rec_en;
            play_en_prev <= play_en;
				
				-- Al terminar de grabar, guardar longitud
				if rec_en_prev = '1' and rec_en = '0' then
					 if full_i = '1' then
						  rec_len <= 63;
					 elsif addr_ptr > 0 then
						  rec_len <= addr_ptr - 1;
					 else
						  rec_len <= 0;
					 end if;
			   end if;

            -- 1. Reinicio de puntero al iniciar grabación o reproducción
            if (rec_en = '1' and rec_en_prev = '0') or
               (play_en = '1' and play_en_prev = '0') then
                addr_ptr   <= 0;
                tick_count <= 0;
                full_i       <= '0';
                end_seq    <= '0';
					 note_hold <= (others => '0');
					 note_out <= (others => '0');
            end if;

            -- 2. Modo Grabación (ST_RECORD)
            if rec_en = '1' then
                ram(addr_ptr) <= note_in;
                note_out <= (others => '0');
                end_seq <= '0';
					 if note_in /= "000000000000" then
						 note_hold <= note_in;            -- recuerda la nota del paso
					 end if;

                if tick_count = TICK_LIMIT - 1 then
                    tick_count <= 0;
						  ram(addr_ptr) <= note_hold;
						  note_hold <= (others => '0');

                    if addr_ptr = 63 then
                        full_i <= '1';
                        -- Notificar a la FSM que la RAM se llenó
                    else
                        addr_ptr <= addr_ptr + 1;
                        full_i <= '0';
                    end if;

                else
                    tick_count <= tick_count + 1;
                end if;

            -- 3. Modo Reproducción (ST_PLAYBACK)
            elsif play_en = '1' then
                note_out <= ram(addr_ptr);
                full_i <= '0';

                if tick_count = TICK_LIMIT - 1 then
                    tick_count <= 0;

                    if addr_ptr = 63 then
                        end_seq <= '1';
                        -- Notificar a la FSM que terminó la secuencia
                        addr_ptr <= 0;
                    else
                        addr_ptr <= addr_ptr + 1;
                        end_seq <= '0';
                    end if;

                else
                    tick_count <= tick_count + 1;
                end if;

            else
                note_out <= (others => '0');
                full_i <= '0';
                end_seq <= '0';
                tick_count <= 0;
            end if;

        end if;
    end process;

end Behavioral;