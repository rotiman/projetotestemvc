inherited frmPedido: TfrmPedido
  Caption = 'Cadastro de Pedidos'
  StyleElements = [seFont, seClient, seBorder]
  TextHeight = 15
  inherited pnlTop: TPanel
    StyleElements = [seFont, seClient, seBorder]
  end
  inherited pnlButtons: TPanel
    StyleElements = [seFont, seClient, seBorder]
    inherited btnExcluir: TBitBtn
      Top = 8
      ExplicitTop = 8
    end
  end
  inherited PageControl: TPageControl
    inherited tsConsulta: TTabSheet
      inherited pnlPesquisa: TPanel
        StyleElements = [seFont, seClient, seBorder]
        inherited lblPesquisar: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtPesquisaCodigo: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtPesquisaDescricao: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited DBGrid: TDBGrid
        DataSource = DataSource
        OnCellClick = DBGridCellClick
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
    end
    inherited tsCadastro: TTabSheet
      inherited pnlCadastro: TPanel
        Top = 105
        Height = 374
        TabOrder = 3
        StyleElements = [seFont, seClient, seBorder]
        ExplicitTop = 105
        ExplicitHeight = 374
        inherited lblCodigo: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtCodigo: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited btnSalvar: TBitBtn
        TabOrder = 4
      end
      object pnlCabecalho: TPanel
        Left = 0
        Top = 0
        Width = 792
        Height = 105
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblNumeroPedido: TLabel
          Left = 16
          Top = 16
          Width = 87
          Height = 15
          Caption = 'N'#250'mero Pedido:'
        end
        object lblCodigoCliente: TLabel
          Left = 16
          Top = 48
          Width = 82
          Height = 15
          Caption = 'C'#243'digo Cliente:'
        end
        object lblNomeCliente: TLabel
          Left = 232
          Top = 48
          Width = 76
          Height = 15
          Caption = 'Nome Cliente:'
        end
        object lblDataPedido: TLabel
          Left = 16
          Top = 80
          Width = 67
          Height = 15
          Caption = 'Data Pedido:'
        end
        object edtNumeroPedido: TEdit
          Left = 107
          Top = 13
          Width = 80
          Height = 23
          Enabled = False
          TabOrder = 0
          Text = '0'
        end
        object edtCodigoCliente: TEdit
          Left = 107
          Top = 45
          Width = 80
          Height = 23
          TabOrder = 1
          OnExit = edtCodigoClienteExit
        end
        object btnBuscarCliente: TButton
          Left = 193
          Top = 43
          Width = 25
          Height = 25
          Caption = '...'
          TabOrder = 2
          OnClick = btnBuscarClienteClick
        end
        object edtNomeCliente: TEdit
          Left = 309
          Top = 45
          Width = 300
          Height = 23
          Enabled = False
          TabOrder = 3
        end
        object edtDataPedido: TDateTimePicker
          Left = 107
          Top = 77
          Width = 100
          Height = 21
          Date = 45292.000000000000000000
          Time = 0.708333333335758700
          TabOrder = 4
        end
        object btnCancelarPedido: TButton
          Left = 674
          Top = 13
          Width = 100
          Height = 25
          Caption = 'Cancelar Pedido'
          TabOrder = 5
          OnClick = btnCancelarPedidoClick
        end
      end
      object pnlItens: TPanel
        Left = 0
        Top = 105
        Width = 792
        Height = 374
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        object lblItens: TLabel
          Left = 16
          Top = 8
          Width = 33
          Height = 13
          Caption = 'Itens:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Tahoma'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object pnlItemControls: TPanel
          Left = 0
          Top = 0
          Width = 792
          Height = 105
          Align = alTop
          BevelOuter = bvLowered
          TabOrder = 0
          object lblCodigoProduto: TLabel
            Left = 10
            Top = 37
            Width = 88
            Height = 15
            Caption = 'C'#243'digo Produto:'
          end
          object lblDescricaoProduto: TLabel
            Left = 238
            Top = 38
            Width = 54
            Height = 15
            Caption = 'Descri'#231#227'o:'
          end
          object lblQuantidade: TLabel
            Left = 13
            Top = 69
            Width = 65
            Height = 15
            Caption = 'Quantidade:'
          end
          object lblValorUnitario: TLabel
            Left = 157
            Top = 67
            Width = 74
            Height = 15
            Caption = 'Valor Unit'#225'rio:'
          end
          object lblTotalItem: TLabel
            Left = 325
            Top = 67
            Width = 55
            Height = 15
            Caption = 'Total Item:'
          end
          object edtCodigoProduto: TEdit
            Left = 104
            Top = 34
            Width = 80
            Height = 23
            TabOrder = 0
            OnExit = edtCodigoProdutoExit
          end
          object btnBuscarProduto: TButton
            Left = 190
            Top = 32
            Width = 25
            Height = 25
            Caption = '...'
            TabOrder = 1
            OnClick = btnBuscarProdutoClick
          end
          object edtDescricaoProduto: TEdit
            Left = 299
            Top = 35
            Width = 300
            Height = 23
            Enabled = False
            TabOrder = 2
          end
          object edtQuantidade: TEdit
            Left = 81
            Top = 66
            Width = 60
            Height = 23
            TabOrder = 3
            Text = '1'
            OnExit = edtQuantidadeExit
          end
          object edtValorUnitario: TEdit
            Left = 236
            Top = 64
            Width = 80
            Height = 23
            TabOrder = 4
            Text = '0,00'
            OnExit = edtValorUnitarioExit
          end
          object edtTotalItem: TEdit
            Left = 387
            Top = 64
            Width = 80
            Height = 23
            Enabled = False
            TabOrder = 5
            Text = '0,00'
          end
          object btnAdicionarItem: TButton
            Left = 485
            Top = 62
            Width = 75
            Height = 25
            Caption = 'Adicionar'
            TabOrder = 6
            OnClick = btnAdicionarItemClick
          end
          object btnRemoverItem: TButton
            Left = 566
            Top = 62
            Width = 75
            Height = 25
            Caption = 'Remover'
            TabOrder = 7
            OnClick = btnRemoverItemClick
          end
          object btnSalvarItem: TButton
            Left = 647
            Top = 62
            Width = 75
            Height = 25
            Caption = 'Salvar Item'
            TabOrder = 8
            OnClick = btnSalvarItemClick
          end
        end
        object grdItens: TStringGrid
          Left = 0
          Top = 105
          Width = 792
          Height = 229
          Align = alClient
          ColCount = 6
          DefaultRowHeight = 20
          FixedCols = 0
          RowCount = 2
          Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
          TabOrder = 1
          OnDblClick = grdItensDblClick
          OnSelectCell = grdItensSelectCell
        end
        object pnlTotal: TPanel
          Left = 0
          Top = 334
          Width = 792
          Height = 40
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 2
          object lblTotalPedido: TLabel
            Left = 600
            Top = 12
            Width = 73
            Height = 13
            Caption = 'Total Pedido:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
          end
          object edtTotalPedido: TEdit
            Left = 674
            Top = 9
            Width = 100
            Height = 21
            Enabled = False
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Tahoma'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            Text = '0,00'
          end
        end
      end
    end
  end
  object DataSource: TDataSource
    DataSet = FDMemTable
    Left = 704
    Top = 8
  end
  object FDMemTable: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 704
    Top = 56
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
end
