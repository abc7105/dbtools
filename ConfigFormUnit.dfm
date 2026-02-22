object ConfigForm: TConfigForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Database Connection Configuration'
  ClientHeight = 400
  ClientWidth = 550
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 550
    Height = 321
    ActivePage = tabAccess
    Align = alTop
    TabOrder = 0
    object tabAccess: TTabSheet
      Caption = 'Access'
      object GroupBoxAccess: TGroupBox
        Left = 0
        Top = 0
        Width = 542
        Height = 293
        Align = alClient
        Caption = 'Microsoft Access Connection'
        TabOrder = 0
        object Label1: TLabel
          Left = 16
          Top = 32
          Width = 82
          Height = 15
          Caption = 'Database File:'
        end
        object edtAccessPath: TEdit
          Left = 16
          Top = 53
          Width = 401
          Height = 23
          TabOrder = 0
        end
        object btnBrowseAccess: TButton
          Left = 423
          Top = 51
          Width = 100
          Height = 25
          Caption = 'Browse...'
          TabOrder = 1
          OnClick = btnBrowseAccessClick
        end
        object btnTestAccess: TButton
          Left = 16
          Top = 96
          Width = 100
          Height = 30
          Caption = 'Test Connection'
          TabOrder = 2
          OnClick = btnTestAccessClick
        end
      end
    end
    object tabSQLite: TTabSheet
      Caption = 'SQLite'
      ImageIndex = 1
      object GroupBoxSQLite: TGroupBox
        Left = 0
        Top = 0
        Width = 542
        Height = 293
        Align = alClient
        Caption = 'SQLite Connection'
        TabOrder = 0
        object Label2: TLabel
          Left = 16
          Top = 32
          Width = 82
          Height = 15
          Caption = 'Database File:'
        end
        object edtSQLitePath: TEdit
          Left = 16
          Top = 53
          Width = 401
          Height = 23
          TabOrder = 0
        end
        object btnBrowseSQLite: TButton
          Left = 423
          Top = 51
          Width = 100
          Height = 25
          Caption = 'Browse...'
          TabOrder = 1
          OnClick = btnBrowseSQLiteClick
        end
        object btnTestSQLite: TButton
          Left = 16
          Top = 96
          Width = 100
          Height = 30
          Caption = 'Test Connection'
          TabOrder = 2
          OnClick = btnTestSQLiteClick
        end
      end
    end
    object tabSQLServer: TTabSheet
      Caption = 'SQL Server'
      ImageIndex = 2
      object GroupBoxSQLServer: TGroupBox
        Left = 0
        Top = 0
        Width = 542
        Height = 293
        Align = alClient
        Caption = 'SQL Server Connection'
        TabOrder = 0
        object Label3: TLabel
          Left = 16
          Top = 32
          Width = 40
          Height = 15
          Caption = 'Server:'
        end
        object Label4: TLabel
          Left = 16
          Top = 81
          Width = 60
          Height = 15
          Caption = 'Database:'
        end
        object Label5: TLabel
          Left = 16
          Top = 130
          Width = 62
          Height = 15
          Caption = 'Username:'
        end
        object edtServer: TEdit
          Left = 16
          Top = 53
          Width = 200
          Height = 23
          TabOrder = 0
        end
        object edtDatabase: TEdit
          Left = 16
          Top = 102
          Width = 200
          Height = 23
          TabOrder = 1
        end
        object edtUsername: TEdit
          Left = 16
          Top = 151
          Width = 200
          Height = 23
          TabOrder = 2
        end
        object edtPassword: TEdit
          Left = 16
          Top = 199
          Width = 200
          Height = 23
          PasswordChar = '*'
          TabOrder = 3
        end
        object Label6: TLabel
          Left = 16
          Top = 178
          Width = 57
          Height = 15
          Caption = 'Password:'
        end
        object btnTestSQLServer: TButton
          Left = 240
          Top = 102
          Width = 100
          Height = 30
          Caption = 'Test Connection'
          TabOrder = 4
          OnClick = btnTestSQLServerClick
        end
      end
    end
  end
  object lblStatus: TLabel
    Left = 16
    Top = 330
    Width = 39
    Height = 15
    Caption = 'Status:'
  end
  object btnOK: TButton
    Left = 376
    Top = 360
    Width = 75
    Height = 30
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 1
    OnClick = btnOKClick
  end
  object btnCancel: TButton
    Left = 457
    Top = 360
    Width = 75
    Height = 30
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 2
  end
  object dlgOpen: TOpenDialog
    Filter = 'Database Files (*.mdb;*.accdb)|*.mdb;*.accdb|All Files (*.*)|*.*'
    Options = [ofPathMustExist, ofFileMustExist, ofEnableSizing]
    Left = 320
    Top = 200
  end
end