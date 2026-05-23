library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_textio.all;
use STD.TEXTIO.all;

entity data_memory is
    port(
        CLK, WE : in  STD_LOGIC;
        A, WD   : in  STD_LOGIC_VECTOR(31 downto 0);
        RD      : out STD_LOGIC_VECTOR(31 downto 0)
    );
end data_memory;

architecture behave of data_memory is
    type ramtype is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    signal RAM : ramtype := (others => (others => '0'));
begin

    process(CLK)
        variable raw_index : integer;
    begin
        if rising_edge(CLK) then
            if not is_X(A) then
                raw_index := to_integer(unsigned(A(31 downto 2)));
                if (raw_index >= 0 and raw_index <= 63) then
                    if WE = '1' then
                        RAM(raw_index) <= WD;
                    end if;
                end if;
            end if;
        end if;
    end process;

    process(A, RAM)
        variable raw_index : integer;
    begin
        if is_X(A) then
            RD <= (others => '0');
        else
            raw_index := to_integer(unsigned(A(31 downto 2)));
            if (raw_index >= 0 and raw_index <= 63) then
                RD <= RAM(raw_index);
            else
                RD <= (others => '0');
            end if;
        end if;
    end process;

end behave;