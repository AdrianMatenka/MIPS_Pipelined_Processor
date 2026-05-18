library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_textio.all;
use STD.TEXTIO.all;

entity instr_memory is
    port(
        CLK     : in STD_LOGIC;
        A       : in  STD_LOGIC_VECTOR(31 downto 0);
        RD      : out STD_LOGIC_VECTOR(31 downto 0)
    );
end instr_memory;

architecture behave of instr_memory is
    type ramtype is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    
    impure function init_ram(file_name : in string) return ramtype is
        file text_file       : text open read_mode is file_name;
        variable text_line   : line;
        variable ram_content : ramtype := (others => (others => '0'));
        variable temp_hex    : std_logic_vector(31 downto 0);
    begin
        for i in 0 to 63 loop
            if not endfile(text_file) then
                readline(text_file, text_line);
                hread(text_line, temp_hex); 
                ram_content(i) := temp_hex;
            end if;
        end loop;
        return ram_content;
    end function;

    signal RAM : ramtype := init_ram("c:/Users/adria/Documents/Harris_Book_Exercises/MIPS_Pipelined_Processor/memfile.txt");

begin

    -- Synchronous read process
    process(CLK)
        variable raw_index : integer;
    begin
        if rising_edge(CLK) then
            if is_X(A) then
                RD <= (others => '0');
            else
                raw_index := to_integer(unsigned(A(31 downto 2)));
                if (raw_index > 63 or raw_index < 0) then
                    RD <= (others => '0'); -- Return zero if address is out of bounds
                else
                    RD <= RAM(raw_index);  -- Data available on the next clock cycle
                end if;
            end if;
        end if;
    end process;

end behave;