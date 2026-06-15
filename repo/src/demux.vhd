-- Module      : demux
-- Description : Registered 1-to-2 demultiplexer.
--               Routes bit_in to either bit_out_1 or bit_out_2
--               based on the control_word signal. The inactive output
--               is held at '0'.
--
-- Ports:
--   clk          : System clock
--   rst          : Synchronous active-high reset
--   bit_in       : Input bit (from bit_generator)
--   control_word : '0' -> route to bit_out_1 | '1' -> route to bit_out_2
--   bit_out_1    : Output channel 1
--   bit_out_2    : Output channel 2

library ieee;
use ieee.std_logic_1164.all;

entity demux is
    port (
        clk          : in  std_logic;
        rst          : in  std_logic;
        bit_in       : in  std_logic;
        control_word : in  std_logic;
        bit_out_1    : out std_logic;
        bit_out_2    : out std_logic
    );
end entity demux;

architecture rtl of demux is
begin
    p_demux : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                bit_out_1 <= '0';
                bit_out_2 <= '0';
            else
                bit_out_1 <= '0';
                bit_out_2 <= '0';
                case control_word is
                    when '0'    => bit_out_1 <= bit_in;
                    when '1'    => bit_out_2 <= bit_in;
                    when others => null;
                end case;
            end if;
        end if;
    end process p_demux;
end architecture rtl;
