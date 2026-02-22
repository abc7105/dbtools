object DataModule1: TDataModule1
  Height = 200
  Width = 300
  PixelsPerInch = 120
  TextHeight = 16
  object ADOConnection1: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=Microsoft.ACE.OLEDB.12.0;Data Source=.\BaseInfo.accdb' +
      ';Persist Security Info=False;'
    LoginPrompt = False
    Mode = cmShareDenyNone
    Provider = 'Microsoft.ACE.OLEDB.12.0'
    Left = 40
    Top = 24
  end
  object FieldQuery: TADOQuery
    Connection = ADOConnection1
    Parameters = <>
    Left = 40
    Top = 88
  end
end