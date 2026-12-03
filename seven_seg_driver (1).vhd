library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity seven_seg_driver is
    Generic (
        DIGITS : integer := 4
    );
    Port ( 
        clk      : in  STD_LOGIC;
        data_in  : in  STD_LOGIC_VECTOR (15 downto 0); -- 4 digit hex @ 4-bit
        seg      : out STD_LOGIC_VECTOR (6 downto 0);
        dp       : out STD_LOGIC;
        an       : out STD_LOGIC_VECTOR (3 downto 0)
    );
end seven_seg_driver;

architecture Behavioral of seven_seg_driver is
    -- Pencacah untuk refresh rate multiplexing (~1 kHz per digit dari clock 100 MHz)
    signal refresh_cnt : unsigned(19 downto 0) := (others => '0');
    signal digit_sel   : unsigned(1 downto 0);
    signal current_hex : STD_LOGIC_VECTOR(3 downto 0);

    -- Fungsi konversi 4-bit Hex (0-F) ke pola seven-segment aktif-rendah (gfedcba)
    function hex_to_seg(hex: STD_LOGIC_VECTOR(3 downto 0)) return STD_LOGIC_VECTOR is
    begin
        case hex is
            when "0000" => return "1000000"; -- 0
            when "0001" => return "1111001"; -- 1
            when "0010" => return "0100100"; -- 2
            when "0011" => return "0110000"; -- 3
            when "0100" => return "0011001"; -- 4
            when "0101" => return "0010010"; -- 5
            when "0110" => return "0000010"; -- 6
            when "0111" => return "1111000"; -- 7
            when "1000" => return "0000000"; -- 8
            when "1001" => return "0010000"; -- 9
            when "1010" => return "0001000"; -- A
            when "1011" => return "0000011"; -- b
            when "1100" => return "1000110"; -- C
            when "1101" => return "0100001"; -- d
            when "1110" => return "0000110"; -- E
            when "1111" => return "0001110"; -- F
            when others => return "0111111"; -- '-'
        end case;
    end function;

begin
    process(clk)
    begin
        if rising_edge(clk) then
            refresh_cnt <= refresh_cnt + 1;
        end if;
    end process;

    -- Gunakan 2 bit teratas (bit 19 & 18) untuk memilih digit aktif
    digit_sel <= refresh_cnt(19 downto 18);

    -- Multiplexing Anoda (aktif rendah) dan pemecahan data 16-bit
    process(digit_sel, data_in)
    begin
        case digit_sel is
            when "00" =>
                an <= "1110"; -- Digit 0 (paling kanan) aktif
                current_hex <= data_in(3 downto 0);
            when "01" =>
                an <= "1101"; -- Digit 1 aktif
                current_hex <= data_in(7 downto 4);
            when "10" =>
                an <= "1011"; -- Digit 2 aktif (dimatikan / bernilai 0)
                current_hex <= data_in(11 downto 8);
            when others =>
                an <= "0111"; -- Digit 3 (paling kiri) aktif (dimatikan / bernilai 0)
                current_hex <= data_in(15 downto 12);
        end case;
    end process;

    seg <= hex_to_seg(current_hex);
    dp  <= '1'; -- Matikan titik desimal

end Behavioral;