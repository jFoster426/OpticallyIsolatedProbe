{ PlaceParts.pas - moves the top-side parts of PCB1.PcbDoc to their planned positions. No tracks are touched.
  Generated on 2026-11-22 from the board as saved at 16:40. Coordinates are mm from the board origin
  (lower-left corner of the 75 x 25 mm outline), rotation in degrees.
  Run it with PCB1.PcbDoc open and active: File > Run Script, browse to this file, choose PlaceParts.
  Not in the list, so not moved: J1, J2, BT1, BT2.
  One Undo (Ctrl+Z) takes the whole move back. }

Var
    Board   : IPCB_Board;
    Missing : String;
    Moved   : Integer;

Function FindComp(Des : String) : IPCB_Component;
Var
    It   : IPCB_BoardIterator;
    Comp : IPCB_Component;
Begin
    Result := Nil;
    It := Board.BoardIterator_Create;
    It.AddFilter_ObjectSet(MkSet(eComponentObject));
    It.AddFilter_LayerSet(MkSet(eTopLayer, eBottomLayer));
    It.AddFilter_Method(eProcessAll);
    Comp := It.FirstPCBObject;
    While Comp <> Nil Do
    Begin
        If Comp.Name.Text = Des Then Result := Comp;
        Comp := It.NextPCBObject;
    End;
    Board.BoardIterator_Destroy(It);
End;

{ rotation first (about the part origin), then the move }
Procedure Put(Des : String; Xmm, Ymm, Rot : Double);
Var
    Comp : IPCB_Component;
Begin
    Comp := FindComp(Des);
    If Comp = Nil Then
    Begin
        Missing := Missing + ' ' + Des;
        Exit;
    End;
    PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
    Comp.Rotation := Rot;
    Comp.MoveByXY(Board.XOrigin + MMsToCoord(Xmm) - Comp.x, Board.YOrigin + MMsToCoord(Ymm) - Comp.y);
    PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
    Moved := Moved + 1;
End;

Procedure PlaceParts;
Begin
    Board := PCBServer.GetCurrentPCBBoard;
    If Board = Nil Then
    Begin
        ShowMessage('Open PCB1.PcbDoc and make it the active document first.');
        Exit;
    End;
    Missing := '';
    Moved := 0;
    PCBServer.PreProcess;
    { right: USB connector on the top edge, mouth outwards, between the legs of the minus clip }
    Put('J5', 64.262, 18.650, 180);
    { left: battery input. F1 stands between the clip legs, Q1 below it, VBAT leaves to the right along the bottom }
    Put('F1', 10.190, 12.573, 270);
    Put('Q1', 10.200, 6.600, 90);
    Put('R1', 7.200, 5.600, 180);
    Put('C1', 10.200, 2.900, 180);
    Put('C2', 13.600, 5.600, 0);
    Put('TP1', 13.500, 3.400, 0);
    { left: latch and lockout in the column beside J2, the optional button in the top-left corner }
    Put('SW1', 8.000, 21.500, 0);
    Put('U1', 19.900, 21.500, 0);
    Put('C3', 22.900, 22.500, 90);
    Put('TP2', 22.900, 19.800, 0);
    Put('U2', 19.900, 16.600, 0);
    Put('R4', 16.500, 18.000, 90);
    Put('C5', 16.500, 15.500, 90);
    Put('Q2', 21.200, 13.600, 90);
    Put('R6', 19.000, 13.000, 180);
    Put('R5', 19.000, 11.800, 0);
    Put('R2', 23.200, 11.800, 90);
    Put('R3', 23.200, 9.400, 90);
    Put('C4', 22.000, 9.400, 90);
    { middle, lower part: U3 and its two power stages (plan offsets are from U3) }
    Put('U3', 39.700, 8.300, 0);
    Put('L1', 33.800, 10.500, 0);
    Put('D1', 38.100, 12.300, 270);
    Put('C9', 41.500, 13.500, 0);
    Put('C10', 46.200, 13.500, 0);
    Put('TP3', 36.700, 14.000, 0);
    Put('C16', 40.050, 11.600, 0);
    Put('R8', 42.550, 11.600, 0);
    Put('C11', 45.000, 11.600, 0);
    Put('R9', 47.450, 11.600, 0);
    Put('C7', 34.200, 6.700, 180);
    Put('C8', 34.200, 4.300, 180);
    Put('R7', 37.800, 5.000, 0);
    Put('C6', 37.800, 3.800, 0);
    Put('C17', 43.800, 10.350, 180);
    Put('C12', 46.400, 10.350, 0);
    Put('R10', 43.600, 9.100, 0);
    Put('R11', 45.900, 9.100, 0);
    Put('C13', 48.250, 9.750, 90);
    Put('L2', 46.200, 5.900, 0);
    Put('D2', 43.000, 4.400, 270);
    Put('C14', 41.700, 1.700, 180);
    Put('C15', 46.400, 1.700, 0);
    Put('TP4', 38.100, 1.700, 0);
    { middle, upper part: U4 with its outputs facing J2 }
    Put('U4', 39.000, 18.600, 180);
    Put('C25', 32.500, 16.300, 270);
    Put('C26', 32.500, 21.300, 90);
    Put('D5', 34.450, 14.400, 270);
    Put('D6', 34.450, 22.600, 270);
    Put('R14', 34.400, 17.200, 90);
    Put('R16', 34.400, 20.000, 90);
    Put('C23', 35.600, 16.600, 90);
    Put('C24', 35.600, 20.600, 90);
    Put('R15', 36.630, 17.200, 90);
    Put('R17', 36.630, 20.000, 90);
    Put('TP5', 37.750, 15.450, 0);
    Put('TP6', 36.000, 23.600, 0);
    Put('D3', 39.600, 15.900, 180);
    Put('D4', 39.600, 21.300, 0);
    Put('C19', 42.200, 16.700, 90);
    Put('C22', 43.000, 18.600, 0);
    Put('C21', 42.200, 20.500, 90);
    Put('C18', 45.500, 17.000, 90);
    Put('C20', 45.500, 21.800, 90);
    Put('FB1', 47.600, 16.000, 90);
    Put('FB2', 47.600, 21.800, 90);
    Put('R13', 42.600, 22.600, 0);
    Put('R12', 42.600, 23.800, 0);
    { right: USB protection under the connector pads }
    Put('U5', 64.300, 15.200, 0);
    Put('R18', 66.400, 15.600, 90);
    Put('R19', 67.500, 15.600, 90);
    Put('C27', 71.300, 15.600, 90);
    Put('TP7', 71.300, 18.000, 0);
    { right: 3.3 V converter along the bottom edge }
    Put('U6', 58.050, 3.200, 0);
    Put('C28', 57.600, 6.300, 0);
    Put('TP9', 59.600, 6.500, 0);
    Put('D7', 61.750, 3.900, 0);
    Put('R20', 61.500, 2.500, 0);
    Put('C31', 61.500, 5.600, 180);
    Put('R22', 61.600, 7.000, 0);
    Put('U7', 64.900, 7.000, 180);
    Put('C29', 64.300, 11.300, 90);
    Put('L3', 70.000, 7.000, 270);
    Put('C30', 65.200, 3.800, 180);
    Put('C32', 69.900, 2.900, 0);
    Put('FB3', 73.100, 3.600, 90);
    Put('C33', 72.900, 11.900, 90);
    Put('TP10', 73.600, 15.600, 0);
    Put('R21', 73.300, 18.000, 90);
    Put('TP8', 57.600, 12.500, 0);
    PCBServer.PostProcess;
    Board.ViewManager_FullUpdate;
    Client.SendMessage('PCB:Zoom', 'Action=Redraw', 255, Client.CurrentView);
    If Missing = '' Then
        ShowMessage(IntToStr(Moved) + ' parts placed.')
    Else
        ShowMessage(IntToStr(Moved) + ' parts placed. Not found on the board:' + Missing);
End;
