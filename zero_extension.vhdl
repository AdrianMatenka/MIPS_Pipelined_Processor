library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sign_or_zero_extension is
    generic (
        WIDTH_IN            : integer := 16;
        WIDTH_OUT           : INTEGER := 32
    );

    port(
        A                   : in STD_LOGIC_VECTOR(WIDTH_IN - 1 downto 0);
        Y                   : out STD_LOGIC_VECTOR(WIDTH_OUT - 1 downto 0)
    );
end;

architecture struct of sign_or_zero_extension is
begin
    
    -- Concatenate the duplicated extension bits with the original input vector
    Y <= (WIDTH_OUT - 1 downto WIDTH_IN => '0') & A;

end struct;