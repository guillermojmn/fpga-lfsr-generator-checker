-- Module      : tb_gen_chk
-- Description : VHDL testbench for generator_checker_top.
--               Runs two test cases:
--                 1) sw=0 : pin_out_1 looped back to pin_in
--                 2) sw=1 : pin_out_2 looped back to pin_in
--               Each case verifies 1,000,000 cycles without errors.

library ieee;
use ieee.std_logic_1164.all;

entity tb_gen_chk is
end entity tb_gen_chk;

architecture tb of tb_gen_chk is

    constant C_CLK_PERIOD  : time    := 20 ns;      -- 50 MHz
    constant C_RST_CYCLES  : integer := 10;
    constant C_TEST_CYCLES : integer := 1_000_000;

    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal en       : std_logic := '1';
    signal sw       : std_logic := '0';
    signal pin_out_1: std_logic;
    signal pin_out_2: std_logic;
    signal pin_in   : std_logic;
    signal bit_ok   : std_logic;
    signal error    : std_logic;

begin

    clk <= not clk after C_CLK_PERIOD / 2;

    -- Physical loopback: pin_in receives the active output
    pin_in <= pin_out_1 when sw = '0' else pin_out_2;

    DUT : entity work.generator_checker_top
        port map (
            clk       => clk,
            rst       => rst,
            en        => en,
            sw        => sw,
            pin_out_1 => pin_out_1,
            pin_out_2 => pin_out_2,
            pin_in    => pin_in,
            bit_ok    => bit_ok,
            error     => error
        );

    p_stim : process
        variable err_count : integer := 0;
    begin

        -- Reset
        rst <= '1';
        for i in 1 to C_RST_CYCLES loop
            wait until rising_edge(clk);
        end loop;
        rst <= '0';

        -- Test case 1: sw=0 (pin_out_1 -> pin_in)
        sw        <= '0';
        err_count := 0;
        for i in 1 to C_TEST_CYCLES loop
            wait until rising_edge(clk);
            if error = '1' then
                err_count := err_count + 1;
            end if;
        end loop;
        assert err_count = 0
            report "FAIL sw=0: " & integer'image(err_count) & " errors"
            severity failure;

        -- Test case 2: sw=1 (pin_out_2 -> pin_in)
        sw <= '1';
        -- Allow a few cycles for the switch to propagate
        for i in 1 to C_RST_CYCLES loop
            wait until rising_edge(clk);
        end loop;
        err_count := 0;
        for i in 1 to C_TEST_CYCLES loop
            wait until rising_edge(clk);
            if error = '1' then
                err_count := err_count + 1;
            end if;
        end loop;
        assert err_count = 0
            report "FAIL sw=1: " & integer'image(err_count) & " errors"
            severity failure;

        report "PASS: all tests completed without errors" severity note;
        std.env.stop;

    end process;

end architecture tb;
