{..............................................................................}
{ Summary: Iterates through all compiled schematic sheets in the active        }
{          project, consolidates parts by MPN, and exports a CSV BOM.          }
{..............................................................................}

Function GetComponentParameter(Comp : ISch_Component; ParamName : String) : String;
Var
    ParamIterator : ISch_Iterator;
    Param         : ISch_Parameter;
Begin
    Result := '';
    ParamIterator := Comp.SchIterator_Create;
    ParamIterator.AddFilter_ObjectSet(MkSet(eParameter));
    Try
        Param := ParamIterator.FirstSchObject;
        While Param <> Nil Do
        Begin
            If AnsiCompareText(Param.Name, ParamName) = 0 Then
            Begin
                Result := Param.Text;
                Break;
            End;
            Param := ParamIterator.NextSchObject;
        End;
    Finally
        Comp.SchIterator_Destroy(ParamIterator);
    End;
End;

Function GetComponentFootprint(Comp : ISch_Component) : String;
Var
    ImplIterator : ISch_Iterator;
    SchImpl      : ISch_Implementation;
Begin
    Result := '';
    ImplIterator := Comp.SchIterator_Create;
    ImplIterator.AddFilter_ObjectSet(MkSet(eImplementation));
    Try
        SchImpl := ImplIterator.FirstSchObject;
        While SchImpl <> Nil Do
        Begin
            If (SchImpl.ModelType = 'PCBLIB') And SchImpl.IsCurrent Then
            Begin
                Result := SchImpl.ModelName;
                Break;
            End;
            SchImpl := ImplIterator.NextSchObject;
        End;
    Finally
        Comp.SchIterator_Destroy(ImplIterator);
    End;
End;

Function EscapeCSV(Val : String) : String;
Begin
    // Wrap fields containing commas or quotes in double quotes
    If (Pos(',', Val) > 0) Or (Pos('"', Val) > 0) Then
    Begin
        Val := StringReplace(Val, '"', '""', MkSet(rfReplaceAll));
        Result := '"' + Val + '"';
    End
    Else
        Result := Val;
End;

Procedure GenerateCSVBOM;
Var
    Workspace      : IWorkspace;
    Project        : IProject;
    Doc            : IDocument;
    SchDoc         : ISch_Document;
    CompIterator   : ISch_Iterator;
    Comp           : ISch_Component;
    BOMList        : TStringList;
    OutputPath     : String;
    I, J, FoundIdx : Integer;
    Designator, Comment, Footprint, Desc, Mfr, RawMPN, DKPN, LCSCPN, Line : String;

    // TStringLists for consolidating parts by MPN
    GrpMPN         : TStringList;
    GrpDesignators : TStringList;
    GrpQty         : TStringList;
    GrpComment     : TStringList;
    GrpFootprint   : TStringList;
    GrpDesc        : TStringList;
    GrpMfr         : TStringList;
    GrpDKPN        : TStringList;
    GrpLCSCPN      : TStringList;
Begin
    Workspace := GetWorkspace;
    If Workspace = Nil Then Exit;

    Project := Workspace.DM_FocusedProject;
    If Project = Nil Then
    Begin
        ShowMessage('No active project found.');
        Exit;
    End;

    // Compile project so logical designators and multi-part components resolve properly
    Project.DM_Compile;

    GrpMPN         := TStringList.Create;
    GrpDesignators := TStringList.Create;
    GrpQty         := TStringList.Create;
    GrpComment     := TStringList.Create;
    GrpFootprint   := TStringList.Create;
    GrpDesc        := TStringList.Create;
    GrpMfr         := TStringList.Create;
    GrpDKPN        := TStringList.Create;
    GrpLCSCPN      := TStringList.Create;
    BOMList        := TStringList.Create;

    Try
        // 1. Collect and consolidate all components across schematic sheets
        For I := 0 To Project.DM_LogicalDocumentCount - 1 Do
        Begin
            Doc := Project.DM_LogicalDocuments(I);
            If Doc.DM_DocumentKind = 'SCH' Then
            Begin
                SchDoc := SchServer.GetSchDocumentByPath(Doc.DM_FullPath);
                If SchDoc = Nil Then
                Begin
                    Client.OpenDocument('SCH', Doc.DM_FullPath);
                    SchDoc := SchServer.GetSchDocumentByPath(Doc.DM_FullPath);
                End;

                If SchDoc <> Nil Then
                Begin
                    CompIterator := SchDoc.SchIterator_Create;
                    CompIterator.AddFilter_ObjectSet(MkSet(eSchComponent));
                    Try
                        Comp := CompIterator.FirstSchObject;
                        While Comp <> Nil Do
                        Begin
                            If Comp.ComponentKind = eComponentKind_Standard Then
                            Begin
                                Designator := Comp.Designator.Text;
                                Comment    := Comp.Comment.Text;
                                Footprint  := GetComponentFootprint(Comp);
                                Desc       := Comp.ComponentDescription;

                                Mfr        := GetComponentParameter(Comp, 'Manufacturer 1');
                                RawMPN     := Trim(GetComponentParameter(Comp, 'Manufacturer 1 Part Number'));
                                DKPN       := GetComponentParameter(Comp, 'DigiKey Part Number');
                                LCSCPN     := GetComponentParameter(Comp, 'LCSC Part Number');

                                // Search existing groups for a matching MPN (only group if MPN is not blank)
                                FoundIdx := -1;
                                If RawMPN <> '' Then
                                Begin
                                    For J := 0 To GrpMPN.Count - 1 Do
                                    Begin
                                        If AnsiCompareText(GrpMPN[J], RawMPN) = 0 Then
                                        Begin
                                            FoundIdx := J;
                                            Break;
                                        End;
                                    End;
                                End;

                                If FoundIdx <> -1 Then
                                Begin
                                    // Match found: append designator and increment quantity
                                    GrpDesignators[FoundIdx] := GrpDesignators[FoundIdx] + ', ' + Designator;
                                    GrpQty[FoundIdx]         := IntToStr(StrToInt(GrpQty[FoundIdx]) + 1);
                                End
                                Else
                                Begin
                                    // New unique part: add entry to lists
                                    GrpMPN.Add(RawMPN);
                                    GrpDesignators.Add(Designator);
                                    GrpQty.Add('1');
                                    GrpComment.Add(Comment);
                                    GrpFootprint.Add(Footprint);
                                    GrpDesc.Add(Desc);
                                    GrpMfr.Add(Mfr);
                                    GrpDKPN.Add(DKPN);
                                    GrpLCSCPN.Add(LCSCPN);
                                End;
                            End;
                            Comp := CompIterator.NextSchObject;
                        End;
                    Finally
                        SchDoc.SchIterator_Destroy(CompIterator);
                    End;
                End;
            End;
        End;

        // 2. Format consolidated groups into CSV
        BOMList.Add('Quantity,Designator,Comment,Footprint,Description,Manufacturer,MPN,DigiKey PN,LCSC PN');

        For I := 0 To GrpMPN.Count - 1 Do
        Begin
            Line := GrpQty[I] + ',' +
                    EscapeCSV(GrpDesignators[I]) + ',' +
                    EscapeCSV(GrpComment[I]) + ',' +
                    EscapeCSV(GrpFootprint[I]) + ',' +
                    EscapeCSV(GrpDesc[I]) + ',' +
                    EscapeCSV(GrpMfr[I]) + ',' +
                    EscapeCSV(GrpMPN[I]) + ',' +
                    EscapeCSV(GrpDKPN[I]) + ',' +
                    EscapeCSV(GrpLCSCPN[I]);
            BOMList.Add(Line);
        End;

        OutputPath := ExtractFilePath(Project.DM_ProjectFullPath) + ChangeFileExt(ExtractFileName(Project.DM_ProjectFullPath), '_BOM.csv');
        BOMList.SaveToFile(OutputPath);
        ShowMessage('BOM exported successfully to:' + #13#10 + OutputPath);
    Finally
        GrpMPN.Free;
        GrpDesignators.Free;
        GrpQty.Free;
        GrpComment.Free;
        GrpFootprint.Free;
        GrpDesc.Free;
        GrpMfr.Free;
        GrpDKPN.Free;
        GrpLCSCPN.Free;
        BOMList.Free;
    End;
End;

