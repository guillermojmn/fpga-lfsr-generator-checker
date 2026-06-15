-- Module      : bit_checker
-- Description : Bit-level checker for the sequence produced by bit_generator.
--               Internally replicates the same 25-bit LFSR (x^25 + x^22 + 1)
--               and compares each incoming bit against the expected value.
--               A 1-cycle pipeline register (expected_ret1) compensates for
--               the output latency of bit_generator.
--
-- Generics:
--   G_SEED  : Must match the seed used in bit_generator
--
-- Ports:
--   clk     : System clock
--   rst     : Synchronous active-high reset
--   en      : Clock enable
--   bit_in  : Bit received from bit_generator output (via physical loopback)
--   bit_ok  : '1' when bit_in matches the expected bit
--   error   : '1' when bit_in does NOT match the expected bit

library ieee;
use ieee.std_logic_1164.all;

entity bit_checker is
    generic (
        G_SEED : std_logic_vector(24 downto 0) := "1010101010101010101010101"
    );
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        en      : in  std_logic;
        bit_in  : in  std_logic;
        bit_ok  : out std_logic;
        error   : out std_logic
    );
end entity bit_checker;

architecture rtl of bit_checker is

    -- Polynomial: x^25 + x^22 + 1  ->  taps at bit 24 and bit 21
    signal lfsr_reg      : std_logic_vector(24 downto 0);
    signal feedback      : std_logic;
    signal expected      : std_logic;
    signal expected_ret1 : std_logic;  -- 1-cycle delay to match generator output latency

begin

    feedback <= lfsr_reg(24) xor lfsr_reg(21);
    expected <= lfsr_reg(24) xor lfsr_reg(12);

    p_checker : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                lfsr_reg      <= G_SEED;
                bit_ok        <= '0';
                error         <= '0';
                expected_ret1 <= '0';
            elsif en = '1' then
                expected_ret1 <= expected;

                if bit_in = expected_ret1 then
                    bit_ok <= '1';
                    error  <= '0';
                else
                    bit_ok <= '0';
                    error  <= '1';
                end if;

                lfsr_reg <= lfsr_reg(23 downto 0) & feedback;
            end if;
        end if;
    end process p_checker;

end architecture rtl;
