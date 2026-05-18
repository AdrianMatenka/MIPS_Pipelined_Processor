library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity adder is
    port(
        Input1          : in STD_LOGIC_VECTOR(31 downto 0);
        Input2          : in STD_LOGIC_VECTOR(31 downto 0);
        Output          : out STD_LOGIC_VECTOR(31 downto 0)
    );
end;

architecture struct of adder is
begin

    Output <= STD_LOGIC_VECTOR(unsigned(Input1) + unsigned(Input2));
    
end struct;