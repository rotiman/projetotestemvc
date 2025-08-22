object dmConnection: TdmConnection
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 480
  Width = 640
  object FDConnection: TFDConnection
    Params.Strings = (
      'Database=rotiman.db'
      'DriverID=SQLite')
    Connected = True
    LoginPrompt = False
    Left = 96
    Top = 64
  end
  object FDPhysSQLiteDriverLink: TFDPhysSQLiteDriverLink
    VendorLib = 'sqlite3.dll'
    Left = 96
    Top = 128
  end
  object FDQuery: TFDQuery
    Connection = FDConnection
    Transaction = FDTransaction
    Left = 200
    Top = 64
  end
  object FDTransaction: TFDTransaction
    Connection = FDConnection
    Left = 200
    Top = 128
  end
end
