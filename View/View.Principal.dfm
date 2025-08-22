object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Sistema Rotiman - Gest'#227'o de Clientes'
  ClientHeight = 600
  ClientWidth = 800
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu
  Position = poScreenCenter
  WindowState = wsMaximized
  OnCreate = FormCreate
  TextHeight = 15
  object pnlPrincipal: TPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 577
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 577
    Width = 800
    Height = 23
    Panels = <
      item
        Width = 200
      end
      item
        Width = 150
      end
      item
        Width = 100
      end>
  end
  object MainMenu: TMainMenu
    Left = 72
    Top = 24
    object mnuCadastros: TMenuItem
      Caption = '&Cadastros'
      object mnuClientes: TMenuItem
        Caption = '&Clientes'
        OnClick = mnuClientesClick
      end
      object mnuProdutos: TMenuItem
        Caption = '&Produtos'
        OnClick = mnuProdutosClick
      end
      object mnuPedidos: TMenuItem
        Caption = 'P&edidos'
        OnClick = mnuPedidosClick
      end
    end
    object mnuConsultas: TMenuItem
      Caption = '&Consultas'
      object mnuConsultaPedidos: TMenuItem
        Caption = 'Consulta de &Pedidos'
        OnClick = mnuConsultaPedidosClick
      end
    end
    object mnuSeparador1: TMenuItem
      Caption = '-'
    end
    object mnuSair: TMenuItem
      Caption = '&Sair'
      ShortCut = 32883
      OnClick = mnuSairClick
    end
  end
end
