-- Module      : generator_checker_top
-- Description : Top-level IP core wrapper.
--               Instantiates a bit_generator, a demux, and a bit_checker
--               to form a hardware loopback test for physical I/O pins.
--
--               The generator produces a pseudo-random LFSR sequence that
--               is routed through the demux to a physical output pin.
--               The checker reads back the signal on pin_in and validates it.
--
--               Typical use: connect pin_out_1 or pin_out_2 to pin_in with
--               a physical cable. The checker flags any mismatch via 'error'.
--
-- Generics:
--   G_SEED    : LFSR seed shared by generator and checker (25 bits, non-zero)
--
-- Ports:
--   clk       : System clock (tested at 50 MHz on ZCU216 RFSoC)
--   rst       : Synchronous active-high reset
--   en        : Global clock enable
--   sw        : Demux select — '0' routes to pin_out_1, '1' to pin_out_2
--   pin_out_1 : Physical output pin 1 (active when sw='0')
--   pin_out_2 : Physical output pin 2 (active when sw='1')
--   pin_in    : Physical input pin (loopback from the active output)
--   bit_ok    : '1' when the received bit matches the expected sequence
--   error     : '1' when a mismatch is detected

library ieee;
use ieee.std_logic_1164.all;

entity generator_checker_top is
    generic (
        G_SEED : std_logic_vector(24 downto 0) := "1010101010101010101010101"
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        en        : in  std_logic;
        sw        : in  std_logic;
        pin_out_1 : out std_logic;
        pin_out_2 : out std_logic;
        pin_in    : in  std_logic;
        bit_ok    : out std_logic;
        error     : out std_logic
    );
end entity generator_checker_top;

architecture rtl of generator_checker_top is

    signal bit_out_int : std_logic;

    component bit_generator is
        generic (G_SEED : std_logic_vector(24 downto 0));
        port (
            clk     : in  std_logic;
            rst     : in  std_logic;
            en      : in  std_logic;
            bit_out : out std_logic
        );
    end component;

    component bit_checker is
        generic (G_SEED : std_logic_vector(24 downto 0));
        port (
            clk    : in  std_logic;
            rst    : in  std_logic;
            en     : in  std_logic;
            bit_in : in  std_logic;
            bit_ok : out std_logic;
            error  : out std_logic
        );
    end component;

    component demux is
        port (
            clk          : in  std_logic;
            rst          : in  std_logic;
            bit_in       : in  std_logic;
            control_word : in  std_logic;
            bit_out_1    : out std_logic;
            bit_out_2    : out std_logic
        );
    end component;

begin

    u_generator : bit_generator
        generic map (G_SEED => G_SEED)
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            bit_out => bit_out_int
        );

    u_demux : demux
        port map (
            clk          => clk,
            rst          => rst,
            bit_in       => bit_out_int,
            control_word => sw,
            bit_out_1    => pin_out_1,
            bit_out_2    => pin_out_2
        );

    u_checker : bit_checker
        generic map (G_SEED => G_SEED)
        port map (
            clk    => clk,
            rst    => rst,
            en     => en,
            bit_in => pin_in,
            bit_ok => bit_ok,
            error  => error
        );

end architecture rtl;
