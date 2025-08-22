object frmConsultaPedidos: TfrmConsultaPedidos
  Left = 0
  Top = 0
  Caption = 'Consulta de Pedidos'
  ClientHeight = 600
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    Color = clNavy
    ParentBackground = False
    TabOrder = 0
  end
  object pnlButtons: TPanel
    Left = 0
    Top = 41
    Width = 900
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object btnPesquisar: TBitBtn
      Left = 16
      Top = 8
      Width = 100
      Height = 35
      Caption = '&Pesquisar'
      TabOrder = 0
      OnClick = btnPesquisarClick
    end
    object btnSair: TBitBtn
      Left = 130
      Top = 8
      Width = 100
      Height = 35
      Caption = '&Sair'
      TabOrder = 1
      OnClick = btnSairClick
    end
  end
  object pnlPesquisa: TPanel
    Left = 0
    Top = 91
    Width = 900
    Height = 134
    Align = alTop
    BevelOuter = bvLowered
    TabOrder = 2
    object lblFiltros: TLabel
      Left = 16
      Top = 8
      Width = 34
      Height = 15
      Caption = 'Filtros'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblCodigoCliente: TLabel
      Left = 16
      Top = 32
      Width = 79
      Height = 15
      Caption = 'C'#243'digo Cliente'
    end
    object lblNomeCliente: TLabel
      Left = 200
      Top = 32
      Width = 73
      Height = 15
      Caption = 'Nome Cliente'
    end
    object lblDataInicio: TLabel
      Left = 16
      Top = 80
      Width = 56
      Height = 15
      Caption = 'Data In'#237'cio'
    end
    object lblDataFim: TLabel
      Left = 200
      Top = 80
      Width = 47
      Height = 15
      Caption = 'Data Fim'
    end
    object edtCodigoCliente: TEdit
      Left = 16
      Top = 48
      Width = 100
      Height = 23
      TabOrder = 0
      OnExit = edtCodigoClienteExit
    end
    object btnBuscarCliente: TBitBtn
      Left = 122
      Top = 48
      Width = 25
      Height = 23
      Caption = '...'
      TabOrder = 1
      OnClick = btnBuscarClienteClick
    end
    object edtNomeCliente: TEdit
      Left = 200
      Top = 48
      Width = 300
      Height = 23
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 2
    end
    object dtpDataInicio: TDateTimePicker
      Left = 16
      Top = 96
      Width = 150
      Height = 23
      Date = 45658.000000000000000000
      Time = 0.708333333335758700
      TabOrder = 3
    end
    object dtpDataFim: TDateTimePicker
      Left = 200
      Top = 96
      Width = 150
      Height = 23
      Date = 45658.000000000000000000
      Time = 0.708333333335758700
      TabOrder = 4
    end
    object chkTodosPedidos: TCheckBox
      Left = 520
      Top = 48
      Width = 150
      Height = 17
      Caption = 'Todos os Pedidos'
      TabOrder = 5
      OnClick = chkTodosPedidosClick
    end
  end
  object pnlGrids: TPanel
    Left = 0
    Top = 225
    Width = 900
    Height = 375
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    ExplicitTop = 211
    ExplicitHeight = 389
    object Splitter: TSplitter
      Left = 0
      Top = 194
      Width = 900
      Height = 3
      Cursor = crVSplit
      Align = alTop
    end
    object DBGridPedidos: TDBGrid
      Left = 0
      Top = 0
      Width = 900
      Height = 194
      Align = alTop
      DataSource = DataSource
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
      OnCellClick = DBGridPedidosClick
      Columns = <
        item
          Expanded = False
          FieldName = 'NumeroPedido'
          Title.Caption = 'N'#250'mero'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'CodigoCliente'
          Title.Caption = 'Cod. Cliente'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NomeCliente'
          Title.Caption = 'Nome Cliente'
          Width = 200
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'DataPedido'
          Title.Caption = 'Data Pedido'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ValorTotal'
          Title.Caption = 'Valor Total'
          Width = 100
          Visible = True
        end>
    end
    object DBGridItens: TDBGrid
      Left = 0
      Top = 197
      Width = 900
      Height = 178
      Align = alClient
      DataSource = DataSourceItens
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      TabOrder = 1
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
      Columns = <
        item
          Expanded = False
          FieldName = 'CodigoProduto'
          Title.Caption = 'Cod. Produto'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'NomeProduto'
          Title.Caption = 'Produto'
          Width = 250
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'Quantidade'
          Title.Caption = 'Qtd'
          Width = 80
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ValorUnitario'
          Title.Caption = 'Vlr Unit'#225'rio'
          Width = 100
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'ValorTotal'
          Title.Caption = 'Vlr Total'
          Width = 100
          Visible = True
        end>
    end
  end
  object DataSource: TDataSource
    DataSet = FDMemTable
    Left = 72
    Top = 280
  end
  object FDMemTable: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 144
    Top = 280
    object FDMemTableNumeroPedido: TIntegerField
      FieldName = 'NumeroPedido'
    end
    object FDMemTableCodigoCliente: TIntegerField
      FieldName = 'CodigoCliente'
    end
    object FDMemTableNomeCliente: TStringField
      FieldName = 'NomeCliente'
      Size = 100
    end
    object FDMemTableDataPedido: TDateField
      FieldName = 'DataPedido'
    end
    object FDMemTableValorTotal: TCurrencyField
      FieldName = 'ValorTotal'
    end
  end
  object DataSourceItens: TDataSource
    DataSet = FDMemTableItens
    Left = 216
    Top = 280
  end
  object FDMemTableItens: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 288
    Top = 280
    object FDMemTableItensCodigoProduto: TIntegerField
      FieldName = 'CodigoProduto'
    end
    object FDMemTableItensNomeProduto: TStringField
      FieldName = 'NomeProduto'
      Size = 100
    end
    object FDMemTableItensQuantidade: TFloatField
      FieldName = 'Quantidade'
    end
    object FDMemTableItensValorUnitario: TCurrencyField
      FieldName = 'ValorUnitario'
    end
    object FDMemTableItensValorTotal: TCurrencyField
      FieldName = 'ValorTotal'
    end
  end
end
