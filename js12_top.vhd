library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity js12_top is
    Port ( 
        clk     : in  STD_LOGIC;
        PS2Clk  : in  STD_LOGIC;
        PS2Data : in  STD_LOGIC;
        led     : out STD_LOGIC_VECTOR (0 downto 0); -- LED(0) untuk indikator tombol ditekan
        seg     : out STD_LOGIC_VECTOR (6 downto 0);
        dp      : out STD_LOGIC;
        an      : out STD_LOGIC_VECTOR (3 downto 0)
    );
end js12_top;

architecture Behavioral of js12_top is
    component ps2_receiver
        Port ( 
            clk        : in  STD_LOGIC;
            ps2_clk    : in  STD_LOGIC;
            ps2_data   : in  STD_LOGIC;
            scan_code  : out STD_LOGIC_VECTOR (7 downto 0);
            data_ready : out STD_LOGIC
        );
    end component;

    component seven_seg_driver
        Generic ( DIGITS : integer := 4 );
        Port ( 
            clk      : in  STD_LOGIC;
            data_in  : in  STD_LOGIC_VECTOR (15 downto 0);
            seg      : out STD_LOGIC_VECTOR (6 downto 0);
            dp       : out STD_LOGIC;
            an       : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    -- Sinyal dari ps2_receiver
    signal raw_scan_code : STD_LOGIC_VECTOR (7 downto 0);
    signal data_ready    : STD_LOGIC;

    -- Sinyal penyimpan dan pengolah Tugas 1 & 2
    signal active_scan_code : STD_LOGIC_VECTOR (7 downto 0) := (others => '0');
    signal ascii_code       : STD_LOGIC_VECTOR (7 downto 0) := (others => '0');
    signal display_data     : STD_LOGIC_VECTOR (15 downto 0);

    -- Sinyal Tugas 2: Break code & LED
    signal is_break_code    : STD_LOGIC := '0';
    signal key_pressed_led  : STD_LOGIC := '0';
    
    -- Tentukan tombol pilihan untuk menyalakan LED(0) (Contoh: 'A' = 0x1C)
    constant TARGET_KEY     : STD_LOGIC_VECTOR (7 downto 0) := x"1C";

begin
    -- 1. Instansiasi modul penerima PS/2
    u_ps2: ps2_receiver port map (
        clk        => clk,
        ps2_clk    => PS2Clk,
        ps2_data   => PS2Data,
        scan_code  => raw_scan_code,
        data_ready => data_ready
    );

    -- 2. Logika Penanganan Make Code & Break Code (0xF0) - TUGAS 2
    process(clk)
    begin
        if rising_edge(clk) then
            if data_ready = '1' then
                if raw_scan_code = x"F0" then
                    -- Terdeteksi awalan break code (tombol akan dilepas)
                    is_break_code <= '1';
                else
                    -- Byte berikutnya adalah scan code tombol
                    if is_break_code = '1' then
                        -- STATUS: TOMBOL DILEPAS (Break Code)
                        is_break_code <= '0'; -- Reset flag break code
                        if raw_scan_code = TARGET_KEY then
                            key_pressed_led <= '0'; -- Padamkan LED(0)
                        end if;
                    else
                        -- STATUS: TOMBOL DITEKAN (Make Code langsung)
                        active_scan_code <= raw_scan_code; -- Update tampilan scan code
                        if raw_scan_code = TARGET_KEY then
                            key_pressed_led <= '1'; -- Nyalakan LED(0)
                        end if;
                    end if;
                end if;
            end if;
        end if;
    end process;

    led(0) <= key_pressed_led;

    -- 3. Tabel Lookup Scan Code Set 2 ke Kode ASCII (Heksadesimal) - TUGAS 1
    with active_scan_code select
        ascii_code <= 
            -- Huruf A - Z
            x"41" when x"1C", -- 'A'
            x"42" when x"32", -- 'B'
            x"43" when x"21", -- 'C'
            x"44" when x"23", -- 'D'
            x"45" when x"24", -- 'E'
            x"46" when x"2B", -- 'F'
            x"47" when x"34", -- 'G'
            x"48" when x"33", -- 'H'
            x"49" when x"43", -- 'I'
            x"4A" when x"3B", -- 'J'
            x"4B" when x"42", -- 'K'
            x"4C" when x"4B", -- 'L'
            x"4D" when x"3A", -- 'M'
            x"4E" when x"31", -- 'N'
            x"4F" when x"44", -- 'O'
            x"50" when x"4D", -- 'P'
            x"51" when x"15", -- 'Q'
            x"52" when x"2D", -- 'R'
            x"53" when x"1B", -- 'S'
            x"54" when x"2C", -- 'T'
            x"55" when x"3C", -- 'U'
            x"56" when x"2A", -- 'V'
            x"57" when x"1D", -- 'W'
            x"58" when x"22", -- 'X'
            x"59" when x"35", -- 'Y'
            x"5A" when x"1A", -- 'Z'
            -- Angka 0 - 9
            x"30" when x"45", -- '0'
            x"31" when x"16", -- '1'
            x"32" when x"1E", -- '2'
            x"33" when x"26", -- '3'
            x"34" when x"25", -- '4'
            x"35" when x"2E", -- '5'
            x"36" when x"36", -- '6'
            x"37" when x"3D", -- '7'
            x"38" when x"3E", -- '8'
            x"39" when x"46", -- '9'
            -- Karakter tambahan umum
            x"20" when x"29", -- 'Space'
            x"0D" when x"5A", -- 'Enter'
            -- Nilai default jika tombol lain ditekan
            x"00" when others;

    -- 4. Gabungkan Scan Code (2 digit kiri) dan Kode ASCII (2 digit kanan)
    display_data <= active_scan_code & ascii_code;

    -- 5. Instansiasi driver seven-segment
    u_7seg: seven_seg_driver 
        generic map ( DIGITS => 4 )
        port map (
            clk     => clk,
            data_in => display_data,
            seg     => seg,
            dp      => dp,
            an      => an
        );

end Behavioral;