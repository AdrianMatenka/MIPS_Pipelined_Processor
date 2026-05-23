library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity control_unit is
    port(
        -- Inputs
        Opcode              : in STD_LOGIC_VECTOR(5 downto 0);
        Funct               : in STD_LOGIC_VECTOR(5 downto 0);
        -- Outputs
        RegWriteD           : out STD_LOGIC;
        MemToRegD           : out STD_LOGIC;
        MemWriteD           : out STD_LOGIC;
        BranchD             : out STD_LOGIC;
        ALUControlD         : out STD_LOGIC_VECTOR(2 downto 0);
        ALUSrcD             : out STD_LOGIC;
        RegDstD             : out STD_LOGIC;
        JumpD               : out STD_LOGIC;
        BranchBneD          : out STD_LOGIC;
        JumpRegD            : out STD_LOGIC;
        LoadByteD           : out STD_LOGIC;
        LuiD                : out STD_LOGIC;
        ExtSelD             : out STD_LOGIC
    );
end;

architecture struct of control_unit is

begin

    process(all)
    begin
        RegWriteD       <= '0';
        MemToRegD       <= '0';
        MemWriteD       <= '0';
        BranchD         <= '0';
        ALUSrcD         <= '0';
        RegDstD         <= '0';
        ALUControlD     <= "000";
        JumpD           <= '0';
        BranchBneD      <= '0';
        JumpRegD        <= '0';
        LoadByteD       <= '0';
        LuiD            <= '0';
        ExtSelD         <= '0';

        case Opcode is
            -- Load Word (LW)
            when "100011" =>    RegWriteD           <= '1';
                                MemToRegD           <= '1';
                                ALUControlD         <= "010";
                                ALUSrcD             <= '1';
            -- Store Word (SW)
            when "101011" =>    MemWriteD           <= '1';
                                ALUControlD         <= "010";
                                ALUSrcD             <= '1';
            -- Branch if Equal (BEQ)
            when "000100" =>    BranchD             <= '1';
                                ALUControlD         <= "110";
            -- Add Immediate (Addi)
            when "001000" =>    RegWriteD           <= '1';
                                ALUControlD         <= "010";
                                ALUSrcD             <= '1';
            -- Jump (J)
            when "000010" =>    JumpD               <= '1';
            -- Or Immediate (Ori)
            when "001101" =>    RegWriteD           <= '1';
                                ALUControlD         <= "001";
                                ALUSrcD             <= '1';
                                ExtSelD             <= '1';
            -- Xor Immediate (Xori)
            when "001110" =>    RegWriteD           <= '1';
                                ALUControlD         <= "100";
                                ALUSrcD             <= '1';
                                ExtSelD             <= '1';
            -- Branch if not Equal (BNE)
            when "000101" =>    ALUControlD         <= "110";
                                BranchBneD          <= '1';
            -- Lui
            when "001111" =>    RegWriteD   <= '1';
                                ALUSrcD     <= '1';
                                RegDstD     <= '0';
                                LuiD        <= '1'; -- <--- NOWY SYGNAŁ!
            -- Load Byte Unsigned (LBU)
            when "100100" =>    RegWriteD   <= '1';
                                MemToRegD   <= '1';
                                ALUControlD <= "010";
                                ALUSrcD     <= '1';
                                LoadByteD   <= '1';
            -- R-type
            when "000000" =>    RegWriteD           <= '1';
                                RegDstD             <= '1';
                                case Funct is
                                    when "100000"   => ALUControlD <= "010";    -- add
                                    when "100010"   => ALUControlD <= "110";    -- sub
                                    when "100100"   => ALUControlD <= "000";    -- and
                                    when "100101"   => ALUControlD <= "001";    -- or
                                    when "101010"   => ALUControlD <= "111";    -- slt
                                    when "000110"   => ALUControlD <= "011";    -- srlv
                                    when "001000" =>    JumpRegD    <= '1';     -- JR
                                                        RegWriteD   <= '0';
                                                        ALUControlD <= "000";
                                    when others     => ALUControlD <= "000";
                                end case;
            when others =>      RegWriteD           <= '0';
                                MemToRegD           <= '0';
                                MemWriteD           <= '0';
                                BranchD             <= '0';
                                ALUControlD         <= "000";
                                ALUSrcD             <= '0';
                                RegDstD             <= '0';
                                JumpRegD            <= '0';
                                LoadByteD           <= '0';
                                LuiD                <= '0';
        end case;

    end process;

end struct;