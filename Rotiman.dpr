program Rotiman;

uses
  Vcl.Forms,
  System.SysUtils,
  Vcl.Themes,
  Vcl.Styles,
  View.Principal in 'View\View.Principal.pas' {frmPrincipal},
  View.Base in 'View\View.Base.pas' {frmBase},
  View.Cliente in 'View\View.Cliente.pas' {frmCliente},
  Model.Interfaces in 'Model\Model.Interfaces.pas',
  Model.Cliente in 'Model\Model.Cliente.pas',
  Model.Connection in 'Model\Model.Connection.pas' {dmConnection: TDataModule},
  Controller.Cliente in 'Controller\Controller.Cliente.pas',
  View.Produto in 'View\View.Produto.pas' {frmProduto},
  Model.Produto in 'Model\Model.Produto.pas',
  Controller.Produto in 'Controller\Controller.Produto.pas',
  View.Pedido in 'View\View.Pedido.pas' {frmPedido},
  Model.Pedido in 'Model\Model.Pedido.pas',
  Controller.Pedido in 'Controller\Controller.Pedido.pas',
  View.ConsultaPedidos in 'View\View.ConsultaPedidos.pas' {frmConsultaPedidos};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TdmConnection, dmConnection);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.CreateForm(TfrmProduto, frmProduto);
  Application.CreateForm(TfrmPedido, frmPedido);
  Application.Run;
end.