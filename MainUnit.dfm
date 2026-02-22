object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'Database Schema Extractor'
  ClientHeight = 600
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = ActionManager1
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object PanelLeft: TPanel
    Left = 0
    Top = 65
    Width = 300
    Height = 516
    Align = alLeft
    BevelOuter = bvNone
    TabOrder = 0
    object TreeViewSchema: TTreeView
      Left = 0
      Top = 0
      Width = 300
      Height = 516
      Align = alClient
      Indent = 19
      TabOrder = 0
      OnClick = TreeViewSchemaClick
    end
  end
  object PanelRight: TPanel
    Left = 300
    Top = 65
    Width = 600
    Height = 516
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object DBGridTables: TDBGrid
      Left = 0
      Top = 0
      Width = 600
      Height = 516
      Align = alClient
      DataSource = DataSourceTables
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
  object ActionToolBar1: TActionToolBar
    Left = 0
    Top = 0
    Width = 900
    Height = 65
    ActionManager = ActionManager1
    Caption = 'ActionToolBar1'
    Color = clMenuBar
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clMenuText
    Font.Height = -14
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    Spacing = 10
    object actConnect: TAction
      Caption = 'Connect to Database'
      ImageIndex = 0
      OnExecute = actConnectExecute
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 581
    Width = 900
    Height = 19
    Panels = <
      item
        Width = 500
      end>
  end
  object Splitter1: TSplitter
    Left = 300
    Top = 65
    Height = 516
    ExplicitLeft = 328
    ExplicitTop = 144
    ExplicitHeight = 100
  end
  object ActionManager1: TActionManager
    ActionBars = <
      item
        Items = <
          item
            Action = actConnect
            Caption = '&Connect'
          end>
        ActionBar = ActionToolBar1
      end>
    Left = 368
    Top = 168
    StyleName = 'Platform Default'
    object actConnect: TAction
      Category = 'Database'
      Caption = 'Connect to Database'
      Hint = 'Connect to database'
    end
  end
  object DataSourceTables: TDataSource
    DataSet = DataModule1.FieldQuery
    Left = 504
    Top = 168
  end
end