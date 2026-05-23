library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity hazard_unit is
    port(
        -- Inputs
        CLK                 : in STD_LOGIC;
        RESET               : in STD_LOGIC;
        -- Signals from control unit
        BranchD             : in STD_LOGIC;
        MemToRegE           : in STD_LOGIC;
        MemToRegM           : in STD_LOGIC;
        RegWriteE           : in STD_LOGIC;
        RegWriteM           : in STD_LOGIC;
        RegWriteW           : in STD_LOGIC;
        BranchBneD          : in STD_LOGIC;
        JumpRegD            : in STD_LOGIC;
        JumpD               : in STD_LOGIC;
        -- Signals from datpath
        LoadByteE           : in STD_LOGIC;
        PCSrcD              : in STD_LOGIC;
        RsD                 : in STD_LOGIC_VECTOR(4 downto 0);
        RtD                 : in STD_LOGIC_VECTOR(4 downto 0);
        RsE                 : in STD_LOGIC_VECTOR(4 downto 0);
        RtE                 : in STD_LOGIC_VECTOR(4 downto 0);
        WriteRegE           : in STD_LOGIC_VECTOR(4 downto 0);
        WriteRegM           : in STD_LOGIC_VECTOR(4 downto 0);
        WriteRegW           : in STD_LOGIC_VECTOR(4 downto 0);
        -- Outputs
        StallF              : out STD_LOGIC;
        StallD              : out STD_LOGIC;
        ForwardAD           : out STD_LOGIC;
        ForwardBD           : out STD_LOGIC;
        FlushE              : out STD_LOGIC;
        ForwardAE           : out STD_LOGIC_VECTOR(1 downto 0);
        ForwardBE           : out STD_LOGIC_VECTOR(1 downto 0);
        FlushD              : out STD_LOGIC
    );
end;

architecture struct of hazard_unit is
begin

    process(all)
        variable lw_stall     : STD_LOGIC;
        variable branch_stall : STD_LOGIC;
    begin
        -- === LOGIKA FORWARDINGU DLA FAZY EXECUTE ===
        
        -- ForwardAE (Wejście SrcAE bloku ALU)
        if (RegWriteM = '1' and WriteRegM /= "00000" and WriteRegM = RsE) then
            ForwardAE <= "10"; -- Forwarding z fazy Memory (wyższy priorytet)
        elsif (RegWriteW = '1' and WriteRegW /= "00000" and WriteRegW = RsE) then
            ForwardAE <= "01"; -- Forwarding z fazy Writeback
        else
            ForwardAE <= "00"; -- Brak hazardu
        end if;

        -- ForwardBE (Wejście SrcBE bloku ALU)
        if (RegWriteM = '1' and WriteRegM /= "00000" and WriteRegM = RtE) then
            ForwardBE <= "10"; -- Forwarding z fazy Memory (wyższy priorytet)
        elsif (RegWriteW = '1' and WriteRegW /= "00000" and WriteRegW = RtE) then
            ForwardBE <= "01"; -- Forwarding z fazy Writeback
        else
            ForwardBE <= "00"; -- Brak hazardu
        end if;
        
        if ((BranchD = '1' or BranchBneD = '1' or JumpRegD = '1') and RegWriteM = '1' and WriteRegM /= "00000" and WriteRegM = RsD) then
            ForwardAD <= '1';
        else
            ForwardAD <= '0';
        end if;

        if ((BranchD = '1' or BranchBneD = '1') and RegWriteM = '1' and WriteRegM /= "00000" and WriteRegM = RtD) then
            ForwardBD <= '1';
        else
            ForwardBD <= '0';
        end if;

        -- === LOGIKA BLOKAD (STALL) ===
        lw_stall := '0';
        branch_stall := '0';

        -- Hazard Load-Use (lw)
        if ((MemToRegE = '1' or LoadByteE = '1') and (WriteRegE = RsD or WriteRegE = RtD)) then
            lw_stall := '1';
        end if;

        -- Hazard dla skoków (bne/beq/jr)
        if (BranchD = '1' or BranchBneD = '1' or JumpRegD = '1') then
            if (RegWriteE = '1' and (WriteRegE = RsD or (WriteRegE = RtD and JumpRegD = '0'))) then
                branch_stall := '1';
            elsif (MemToRegM = '1' and (WriteRegM = RsD or (WriteRegM = RtD and JumpRegD = '0'))) then
                branch_stall := '1';
            end if;
        end if;

        -- Przypisanie sygnałów blokady potoku
        if (lw_stall = '1' or branch_stall = '1') then
            StallF <= '1';
            StallD <= '1';
        else
            StallF <= '0';
            StallD <= '0';
        end if;

        -- POPRAWIONY FLUSH E: Czyści Execute przy blokadach ORAZ przy każdym udanym skoku
        if (lw_stall = '1' or branch_stall = '1' or PCSrcD = '1' or JumpD = '1' or JumpRegD = '1') then
            FlushE <= '1';
        else
            FlushE <= '0';
        end if;

        FlushD <= (PCSrcD or JumpD or JumpRegD) and not (lw_stall or branch_stall);

    end process;

end struct;