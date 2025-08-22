unit View.Principal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ComCtrls, Vcl.ExtCtrls,
  Vcl.StdCtrls, Model.Connection, System.UITypes, View.ConsultaPedidos;

type
  TfrmPrincipal = class(TForm)
    MainMenu: TMainMenu;
    mnuCadastros: TMenuItem;
    mnuClientes: TMenuItem;
    mnuProdutos: TMenuItem;
    mnuPedidos: TMenuItem;
    mnuConsultas: TMenuItem;
    mnuConsultaPedidos: TMenuItem;
    mnuSair: TMenuItem;
    StatusBar: TStatusBar;
    pnlPrincipal: TPanel;
    mnuSeparador1: TMenuItem;
    procedure mnuClientesClick(Sender: TObject);
    procedure mnuProdutosClick(Sender: TObject);
    procedure mnuPedidosClick(Sender: TObject);
    procedure mnuConsultaPedidosClick(Sender: TObject);
    procedure mnuSairClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    procedure ConfigurarInterface;
    procedure AtualizarStatusBar;
  public
    { Public declarations }
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  View.Cliente, View.Produto, View.Pedido;

{$R *.dfm}

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  ConfigurarInterface;
  AtualizarStatusBar;
end;

procedure TfrmPrincipal.mnuClientesClick(Sender: TObject);
var
  frmCliente: TfrmCliente;
begin
  try
    frmCliente := TfrmCliente.Create(Self);
    try
      frmCliente.ShowModal;
    finally
      frmCliente.Free;
    end;
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao abrir cadastro de clientes: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmPrincipal.mnuProdutosClick(Sender: TObject);
var
  frmProduto: TfrmProduto;
begin
  try
    frmProduto := TfrmProduto.Create(Self);
    try
      frmProduto.ShowModal;
    finally
      frmProduto.Free;
    end;
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao abrir cadastro de produtos: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmPrincipal.mnuPedidosClick(Sender: TObject);
var
  frmPedido: TfrmPedido;
begin
  try
    frmPedido := TfrmPedido.Create(Self);
    try
      frmPedido.ShowModal;
    finally
      frmPedido.Free;
    end;
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao abrir cadastro de pedidos: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmPrincipal.mnuSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmPrincipal.AtualizarStatusBar;
begin
  StatusBar.Panels[0].Text := 'Sistema - Versão 1.0';
  StatusBar.Panels[1].Text := 'Usuário: Administrador';
  StatusBar.Panels[2].Text := 'Data: ' + DateToStr(Now);
end;

procedure TfrmPrincipal.ConfigurarInterface;
begin
  Caption := 'Sistema Exemplo';
  WindowState := wsMaximized;
  Position := poScreenCenter;
  StatusBar.Panels.Clear;
  StatusBar.Panels.Add.Width := 200;
  StatusBar.Panels.Add.Width := 150;
  StatusBar.Panels.Add.Width := 100;
end;

procedure TfrmPrincipal.mnuConsultaPedidosClick(Sender: TObject);
var
  frmConsultaPedidos: TfrmConsultaPedidos;
begin
  try
    frmConsultaPedidos := TfrmConsultaPedidos.Create(Self);
    try
      frmConsultaPedidos.ShowModal;
    finally
      frmConsultaPedidos.Free;
    end;
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao abrir consulta de pedidos: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

end.