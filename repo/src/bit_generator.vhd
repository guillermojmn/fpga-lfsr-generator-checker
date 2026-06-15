-- Module      : bit_generator
-- Description : Pseudo-random bit sequence generator.
--               25-bit Fibonacci LFSR with polynomial x^25 + x^22 + 1.
--               Period: 2^25 - 1 = 33,554,431 cycles (~671 ms @ 50 MHz).
--
-- Generics:
--   G_SEED  : Initial seed (25 bits, must not be all-zero)
--
-- Ports:
--   clk     : System clock
--   rst     : Synchronous active-high reset
--   en      : Clock enable
--   bit_out : Generated pseudo-random bit

library ieee;
use ieee.std_logic_1164.all;

entity bit_generator is
    generic (
        G_SEED : std_logic_vector(24 downto 0) := "1010101010101010101010101"
    );
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        en      : in  std_logic;
        bit_out : out std_logic
    );
end entity bit_generator;

architecture rtl of bit_generator is

    -- Polynomial: x^25 + x^22 + 1  ->  taps at bit 24 and bit 21
    -- Shift direction: MSB out, feedback inserted at LSB
    signal lfsr_reg : std_logic_vector(24 downto 0);
    signal feedback : std_logic;

begin

    feedback <= lfsr_reg(24) xor lfsr_reg(21);

    p_lfsr : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                lfsr_reg <= G_SEED;
            elsif en = '1' then
                lfsr_reg <= lfsr_reg(23 downto 0) & feedback;
            end if;
        end if;
    end process p_lfsr;

    -- Output: XOR of two taps for better bit distribution
    bit_out <= lfsr_reg(24) xor lfsr_reg(12);

end architecture rtl;
