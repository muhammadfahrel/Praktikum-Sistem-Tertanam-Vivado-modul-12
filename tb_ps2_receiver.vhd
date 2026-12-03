library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ps2_receiver is
-- Entity testbench kosong
end tb_ps2_receiver;

architecture Behavioral of tb_ps2_receiver is
    component ps2_receiver
        Port ( 
            clk        : in  STD_LOGIC;
            ps2_clk    : in  STD_LOGIC;
            ps2_data   : in  STD_LOGIC;
            scan_code  : out STD_LOGIC_VECTOR (7 downto 0);
            data_ready : out STD_LOGIC
        );
    end component;

    signal clk        : STD_LOGIC := '0';
    signal ps2_clk    : STD_LOGIC := '1';
    signal ps2_data   : STD_LOGIC := '1';
    signal scan_code  : STD_LOGIC_VECTOR (7 downto 0);
    signal data_ready : STD_LOGIC;

    constant CLK_PERIOD     : time := 10 ns; -- 100 MHz
    constant PS2_CLK_PERIOD : time := 60 us; -- ~16.7 kHz

    -- Prosedur bantu untuk mengirim 1 bit PS/2
    procedure send_ps2_bit(
        constant bit_val : in  STD_LOGIC;
        signal   p_clk   : out STD_LOGIC;
        signal   p_data  : out STD_LOGIC
    ) is
    begin
        p_data <= bit_val;
        wait for PS2_CLK_PERIOD / 4;
        p_clk  <= '0'; -- Tepi turun (data disampel di sini)
        wait for PS2_CLK_PERIOD / 2;
        p_clk  <= '1'; -- Tepi naik
        wait for PS2_CLK_PERIOD / 4;
    end procedure;

begin
    uut: ps2_receiver port map (
        clk        => clk,
        ps2_clk    => ps2_clk,
        ps2_data   => ps2_data,
        scan_code  => scan_code,
        data_ready => data_ready
    );

    -- Pembangkit clock sistem 100 MHz
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimulus pengiriman 1 frame PS/2 (Tombol 'A' -> 0x1C -> biner 00011100)
    -- Urutan frame 11 bit (LSB dulu): Start(0), Data(0,0,1,1,1,0,0,0), Odd Parity(0), Stop(1)
    stim_proc: process
        -- Frame disusun dari indeks 0 (Start) ke 10 (Stop)
        constant TEST_FRAME : STD_LOGIC_VECTOR(10 downto 0) := "1" & "0" & "00011100" & "0";
    begin
        wait for 100 ns;

        -- Kirim 11 bit satu per satu
        for i in 0 to 10 loop
            send_ps2_bit(TEST_FRAME(i), ps2_clk, ps2_data);
        end loop;

        -- Tunggu sejenak agar sinkronisasi FF selesai memproses bit ke-11
        wait for 100 ns;

        -- Verifikasi menggunakan assert
        assert (scan_code = x"1C")
            report "GAGAL: scan_code tidak sesuai! Diharapkan 0x1C."
            severity error;

        report "SUKSES: Simulasi frame PS/2 berhasil terbaca 0x1C!" severity note;
        wait;
    end process;

end Behavioral;