inherited frmProduto: TfrmProduto
  Caption = 'Cadastro de Produtos'
  ClientHeight = 470
  ClientWidth = 1136
  WindowState = wsMaximized
  StyleElements = [seFont, seClient, seBorder]
  ExplicitWidth = 1152
  ExplicitHeight = 509
  TextHeight = 15
  inherited pnlTop: TPanel
    Width = 1136
    StyleElements = [seFont, seClient, seBorder]
    ExplicitWidth = 1136
  end
  inherited pnlButtons: TPanel
    Width = 1136
    StyleElements = [seFont, seClient, seBorder]
    ExplicitWidth = 1136
    inherited btnExcluir: TBitBtn
      Top = 8
      ExplicitTop = 8
    end
    inherited btnSair: TBitBtn
      Left = 357
      Top = 9
      ExplicitLeft = 357
      ExplicitTop = 9
    end
  end
  inherited PageControl: TPageControl
    Width = 1136
    Height = 379
    ActivePage = tsConsulta
    ExplicitWidth = 1136
    ExplicitHeight = 379
    inherited tsConsulta: TTabSheet
      ExplicitWidth = 1128
      ExplicitHeight = 349
      inherited pnlPesquisa: TPanel
        Width = 1128
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 1128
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
        Width = 1128
        Height = 289
        DataSource = DataSource
      end
    end
    inherited tsCadastro: TTabSheet
      ExplicitWidth = 1128
      ExplicitHeight = 349
      object lblDescricao: TLabel [0]
        Left = 16
        Top = 56
        Width = 51
        Height = 15
        Caption = 'Descri'#231#227'o'
      end
      object lblPrecoVenda: TLabel [1]
        Left = 16
        Top = 96
        Width = 81
        Height = 15
        Caption = 'Pre'#231'o de Venda'
      end
      inherited pnlCadastro: TPanel
        Width = 1128
        Height = 349
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 1128
        ExplicitHeight = 349
        inherited lblCodigo: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtCodigo: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited btnSalvar: TBitBtn
        Left = 14
        Top = 141
        TabOrder = 3
        ExplicitLeft = 14
        ExplicitTop = 141
      end
      inherited btnCancelar: TBitBtn
        Left = 95
        Top = 141
        TabOrder = 4
        ExplicitLeft = 95
        ExplicitTop = 141
      end
      object edtDescricao: TEdit
        Left = 16
        Top = 72
        Width = 400
        Height = 23
        MaxLength = 100
        TabOrder = 1
      end
      object edtPrecoVenda: TEdit
        Left = 16
        Top = 112
        Width = 120
        Height = 23
        TabOrder = 2
        OnKeyPress = edtPrecoVendaKeyPress
      end
    end
  end
  object DataSource: TDataSource
    DataSet = FDMemTable
    Left = 400
    Top = 200
  end
  object FDMemTable: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 400
    Top = 248
    object FDMemTableCodigo: TIntegerField
      FieldName = 'Codigo'
    end
    object FDMemTableDescricao: TStringField
      FieldName = 'Descricao'
      Size = 100
    end
    object FDMemTablePrecoVenda: TCurrencyField
      FieldName = 'PrecoVenda'
      DisplayFormat = '#,##0.00'
    end
  end
end
