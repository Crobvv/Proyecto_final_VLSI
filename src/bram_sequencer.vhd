----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: bram_sequencer.vhd
--
-- Descripción:
-- Secuenciador musical de 64 eventos con duración individual.
-- Cada evento almacena:
--   - 12 bits: nota musical o silencio.
--   - 16 bits: duración en intervalos de 10 ms.
--
-- Reloj: 50 MHz
-- Resolución temporal: 10 ms
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bram_sequencer is
    Port (
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;

        rec_en        : in  STD_LOGIC;
        play_en       : in  STD_LOGIC;
        btn_play_stop : in  STD_LOGIC;

        note_in       : in  STD_LOGIC_VECTOR(11 downto 0);
        note_out      : out STD_LOGIC_VECTOR(11 downto 0);

        full          : out STD_LOGIC
    );
end bram_sequencer;

architecture Behavioral of bram_sequencer is

    -- Memoria: 64 eventos de 28 bits
    -- [27:16] = Nota
    -- [15:0]  = Duración en unidades de 10 ms
    type ram_type is array (0 to 63) of
        STD_LOGIC_VECTOR(27 downto 0);

    signal ram : ram_type := (others => (others => '0'));

    -- Temporización de 10 ms a 50 MHz
    constant TICK_LIMIT : integer := 500000;

    signal rec_tick  : integer range 0 to TICK_LIMIT - 1 := 0;
    signal play_tick : integer range 0 to TICK_LIMIT - 1 := 0;

    -- Control de grabación
    signal rec_active : STD_LOGIC := '0';

    signal event_count : integer range 0 to 64 := 0;

    signal current_note : STD_LOGIC_VECTOR(11 downto 0) :=
        (others => '0');

    signal event_elapsed : integer range 0 to 65535 := 0;

    signal full_i : STD_LOGIC := '0';

    -- Control de reproducción
    signal play_active  : STD_LOGIC := '0';
    signal play_started : STD_LOGIC := '0';

    signal play_index : integer range 0 to 63 := 0;

    signal play_remaining : integer range 0 to 65535 := 0;

    signal note_out_i : STD_LOGIC_VECTOR(11 downto 0) :=
        (others => '0');

    signal end_seq_i : STD_LOGIC := '0';

begin

    note_out <= note_out_i;
    full     <= full_i;

    process(clk, rst)

        variable commit_event    : boolean;
        variable commit_note     : STD_LOGIC_VECTOR(11 downto 0);
        variable commit_duration : integer range 1 to 65535;

    begin

        if rst = '0' then

            rec_tick       <= 0;
            play_tick      <= 0;

            rec_active     <= '0';
            event_count    <= 0;
            current_note   <= (others => '0');
            event_elapsed  <= 0;

            full_i         <= '0';

            play_active    <= '0';
            play_started   <= '0';
            play_index     <= 0;
            play_remaining <= 0;

            note_out_i     <= (others => '0');
            end_seq_i      <= '0';

        elsif rising_edge(clk) then

            commit_event := false;
            commit_note := (others => '0');
            commit_duration := 1;

            ------------------------------------------------
            -- 1. MODO GRABACIÓN
            ------------------------------------------------

            if rec_en = '1' then

                play_active  <= '0';
                play_started <= '0';
                play_tick    <= 0;
                note_out_i   <= (others => '0');
                end_seq_i    <= '0';

                if btn_play_stop = '1' then

                    if rec_active = '1' then

                        -- Finalizar grabación
                        commit_event := true;
                        commit_note := current_note;

                        if event_elapsed > 0 then
                            commit_duration := event_elapsed;
                        end if;

                        rec_active <= '0';
                        rec_tick <= 0;

                    else

                        -- Iniciar grabación nueva
                        event_count <= 0;
                        full_i <= '0';
                        end_seq_i <= '0';

                        rec_active <= '1';
                        rec_tick <= 0;

                        current_note <= note_in;
                        event_elapsed <= 0;

                    end if;

                elsif rec_active = '1' then

                    -- Temporizador de eventos
                    if rec_tick = TICK_LIMIT - 1 then

                        rec_tick <= 0;

                        -- Detectar cambio de nota o silencio
                        if note_in /= current_note then

                            commit_event := true;
                            commit_note := current_note;

                            if event_elapsed > 0 then
                                commit_duration := event_elapsed;
                            end if;

                            current_note <= note_in;
                            event_elapsed <= 0;

                        else

                            if event_elapsed < 65535 then
                                event_elapsed <= event_elapsed + 1;
                            end if;

                        end if;

                    else
                        rec_tick <= rec_tick + 1;
                    end if;

                end if;

            ------------------------------------------------
            -- 2. SALIDA DEL MODO GRABACIÓN
            ------------------------------------------------

            elsif rec_active = '1' then

                -- Guardar el último evento al cambiar de modo
                commit_event := true;
                commit_note := current_note;

                if event_elapsed > 0 then
                    commit_duration := event_elapsed;
                end if;

                rec_active <= '0';
                rec_tick <= 0;

                note_out_i <= (others => '0');

            ------------------------------------------------
            -- 3. MODO REPRODUCCIÓN
            ------------------------------------------------

            elsif play_en = '1' then

                if btn_play_stop = '1' then

                    if play_active = '1' then

                        -- Pausar reproducción
                        play_active <= '0';
                        note_out_i <= (others => '0');

                    elsif play_started = '0' or end_seq_i = '1' then

                        -- Iniciar o reiniciar reproducción
                        if event_count = 0 then

                            end_seq_i <= '1';
                            note_out_i <= (others => '0');
                            play_active <= '0';
                            play_started <= '0';

                        else

                            play_index <= 0;

                            note_out_i <= ram(0)(27 downto 16);

                            if unsigned(ram(0)(15 downto 0)) = 0 then
                                play_remaining <= 1;
                            else
                                play_remaining <=
                                    to_integer(unsigned(ram(0)(15 downto 0)));
                            end if;

                            play_tick <= 0;
                            play_active <= '1';
                            play_started <= '1';
                            end_seq_i <= '0';

                        end if;

                    else

                        -- Reanudar desde donde se pausó
                        play_active <= '1';
                        note_out_i <= ram(play_index)(27 downto 16);

                    end if;

                elsif play_active = '1' then

                    -- Temporizador de reproducción
                    if play_tick = TICK_LIMIT - 1 then

                        play_tick <= 0;

                        if play_remaining > 1 then

                            play_remaining <= play_remaining - 1;

                        else

                            -- Pasar al siguiente evento
                            if play_index + 1 < event_count then

                                play_index <= play_index + 1;

                                note_out_i <=
                                    ram(play_index + 1)(27 downto 16);

                                if unsigned(
                                    ram(play_index + 1)(15 downto 0)
                                ) = 0 then

                                    play_remaining <= 1;

                                else

                                    play_remaining <= to_integer(
                                        unsigned(
                                            ram(play_index + 1)(15 downto 0)
                                        )
                                    );

                                end if;

                            else

                                -- Fin de la secuencia
                                play_active <= '0';
                                note_out_i <= (others => '0');
                                end_seq_i <= '1';

                            end if;

                        end if;

                    else
                        play_tick <= play_tick + 1;
                    end if;

                end if;

            ------------------------------------------------
            -- 4. FUERA DE GRABACIÓN Y REPRODUCCIÓN
            ------------------------------------------------

            else

                play_active  <= '0';
                play_started <= '0';
                play_tick    <= 0;

                note_out_i <= (others => '0');
                end_seq_i <= '0';

            end if;

            ------------------------------------------------
            -- 5. ESCRITURA DE EVENTOS EN MEMORIA
            ------------------------------------------------

            if commit_event then

                if event_count < 64 then

                    ram(event_count) <=
                        commit_note &
                        std_logic_vector(
                            to_unsigned(commit_duration, 16)
                        );

                    if event_count = 63 then

                        event_count <= 64;
                        full_i <= '1';
                        rec_active <= '0';

                    else

                        event_count <= event_count + 1;

                    end if;

                end if;

            end if;

        end if;

    end process;

end Behavioral;
