unit View.Cliente;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, View.Base, Vcl.ComCtrls, Vcl.Grids,
  Vcl.DBGrids, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  Model.Interfaces, Controller.Cliente, System.Generics.Collections, System.UITypes;

type
  TfrmCliente = class(TfrmBase)
    lblNome: TLabel;
    edtNome: TEdit;
    lblCidade: TLabel;
    edtCidade: TEdit;
    lblUF: TLabel;
    edtUF: TEdit;
    DataSource: TDataSource;
    FDMemTable: TFDMemTable;
    FDMemTableCodigo: TIntegerField;
    FDMemTableNome: TStringField;
    FDMemTableCidade: TStringField;
    FDMemTableUF: TStringField;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure DBGridCellClick(Column: TColumn);
    procedure btnPesquisarClick(Sender: TObject);
    procedure DBGridDblClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  private
    FController: TClienteController;
    FClienteAtual: ICliente;
    FListaClientes: TList<ICliente>;
    
    procedure ConfigurarGrid;
    procedure ConfigurarMemTable;
    procedure CarregarClientesNoGrid(const AClientes: TList<ICliente>);
    procedure SelecionarRegistroGrid;
  protected
    procedure CarregarDados; override;
    procedure NovoRegistro; override;
    procedure EditarRegistro; override;
    procedure ExcluirRegistro; override;
    procedure SalvarRegistro; override;
    procedure CancelarEdicao; override;
    procedure PesquisarPorCodigo(const ACodigo: string); override;
    procedure PesquisarPorDescricao(const ADescricao: string); override;
    procedure PreencherCampos; override;
    function ValidarCampos: Boolean; override;
  public
    { Public declarations }
  end;

var
  frmCliente: TfrmCliente;

implementation

uses
  Model.Cliente, Model.Connection;

{$R *.dfm}

{ TfrmCliente }

procedure TfrmCliente.FormCreate(Sender: TObject);
begin
  inherited;

  try
    FController := TClienteController.Create;
    FClienteAtual := nil;
    FListaClientes := nil;

    ConfigurarMemTable;
    ConfigurarGrid;

    Caption := 'Cadastro de Clientes';
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao inicializar formulário de clientes: ' + E.Message, mtError, [mbOK], 0);
      Close;
    end;
  end;
end;

procedure TfrmCliente.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaClientes) then
    FListaClientes.Free;

  if Assigned(FController) then
    FController.Free;

  inherited;
end;

procedure TfrmCliente.ConfigurarGrid;
begin
  DBGrid.DataSource := DataSource;
  DBGrid.Columns[0].Title.Caption := 'CODIGO';
  DBGrid.Columns[0].Width := 80;
  DBGrid.Columns[1].Title.Caption := 'NOME';
  DBGrid.Columns[1].Width := 250;
  DBGrid.Columns[2].Title.Caption := 'CIDADE';
  DBGrid.Columns[2].Width := 150;
  DBGrid.Columns[3].Title.Caption := 'UF';
  DBGrid.Columns[3].Width := 50;
end;

procedure TfrmCliente.ConfigurarMemTable;
begin
  FDMemTable.Close;
  FDMemTable.FieldDefs.Clear;

  FDMemTable.FieldDefs.Add('Codigo', ftInteger);
  FDMemTable.FieldDefs.Add('Nome', ftString, 100);
  FDMemTable.FieldDefs.Add('Cidade', ftString, 50);
  FDMemTable.FieldDefs.Add('UF', ftString, 2);

  FDMemTable.CreateDataSet;
  DataSource.DataSet := FDMemTable;
end;

procedure TfrmCliente.CarregarClientesNoGrid(const AClientes: TList<ICliente>);
var
  Cliente: ICliente;
begin
  FDMemTable.Close;
  FDMemTable.Open;
  FDMemTable.EmptyDataSet;

  if Assigned(AClientes) then
  begin
    for Cliente in AClientes do
    begin
      FDMemTable.Append;
      FDMemTable.FieldByName('Codigo').AsInteger := Cliente.Codigo;
      FDMemTable.FieldByName('Nome').AsString := Cliente.Nome;
      FDMemTable.FieldByName('Cidade').AsString := Cliente.Cidade;
      FDMemTable.FieldByName('UF').AsString := Cliente.UF;
      FDMemTable.Post;
    end;
  end;

  FDMemTable.First;
end;

procedure TfrmCliente.SelecionarRegistroGrid;
begin
  if not FDMemTable.IsEmpty then
  begin
    RegistroSelecionado := FDMemTable.FieldByName('Codigo').AsInteger;
  end
  else
  begin
    RegistroSelecionado := 0;
  end;
end;

procedure TfrmCliente.DBGridCellClick(Column: TColumn);
begin
  SelecionarRegistroGrid;
  inherited;

end;

procedure TfrmCliente.DBGridDblClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;

end;

procedure TfrmCliente.CarregarDados;
begin
  try
    if Assigned(FListaClientes) then
      FListaClientes.Free;

    FListaClientes := FController.ListarTodosClientes;
    CarregarClientesNoGrid(FListaClientes);
    SelecionarRegistroGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar dados dos clientes: ' + E.Message);
  end;
end;

procedure TfrmCliente.NovoRegistro;
begin
  try
    FClienteAtual := FController.NovoCliente;
    edtCodigo.Clear;
    edtNome.Clear;
    edtCidade.Clear;
    edtUF.Clear;

    if edtCodigo.CanFocus then
      edtCodigo.SetFocus;
  except
    on E: Exception do
      raise Exception.Create('Erro ao criar novo cliente: ' + E.Message);
  end;
end;

procedure TfrmCliente.EditarRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para edição');

    FClienteAtual := FController.BuscarClientePorCodigo(RegistroSelecionado);

    if FClienteAtual = nil then
      raise Exception.Create('Cliente não encontrado para edição');

    PreencherCampos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao editar cliente: ' + E.Message);
  end;
end;

procedure TfrmCliente.ExcluirRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para exclusão');

    FController.ExcluirCliente(RegistroSelecionado);
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir cliente: ' + E.Message);
  end;
end;

procedure TfrmCliente.SalvarRegistro;
var
  CodigoDigitado: Integer;
begin
  try
    if FClienteAtual = nil then
      FClienteAtual := FController.NovoCliente;

    if Trim(edtCodigo.Text) <> '' then
      CodigoDigitado := StrToIntDef(edtCodigo.Text, 0)
    else
      raise Exception.Create('Código é obrigatório');

    if not ModoEdicao then
    begin
      if FController.ClienteExiste(CodigoDigitado) then
      begin
        MessageDlg('Código informado já existe na base de dados!', mtWarning, [mbOK], 0);
        if edtCodigo.CanFocus then
          edtCodigo.SetFocus;
        Exit;
      end;
    end;

    FClienteAtual.Codigo := CodigoDigitado;
    FClienteAtual.Nome := Trim(edtNome.Text);
    FClienteAtual.Cidade := Trim(edtCidade.Text);
    FClienteAtual.UF := UpperCase(Trim(edtUF.Text));

    if not FController.SalvarCliente(FClienteAtual) then
      raise Exception.Create('Falha ao salvar cliente');

    FClienteAtual := nil;
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar cliente: ' + E.Message);
  end;
end;

procedure TfrmCliente.btnAlterarClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;

end;

procedure TfrmCliente.btnExcluirClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;

end;

procedure TfrmCliente.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  edtPesquisaCodigo.Clear;
  edtPesquisaDescricao.Clear;
end;

procedure TfrmCliente.CancelarEdicao;
begin
  FClienteAtual := nil;

  edtCodigo.Clear;
  edtNome.Clear;
  edtCidade.Clear;
  edtUF.Clear;
end;

procedure TfrmCliente.PesquisarPorCodigo(const ACodigo: string);
var
  Cliente: ICliente;
  Lista: TList<ICliente>;
begin
  try
    Cliente := FController.BuscarClientePorCodigo(StrToIntDef(ACodigo, 0));

    if Cliente <> nil then
    begin
      Lista := TList<ICliente>.Create;
      try
        Lista.Add(Cliente);
        CarregarClientesNoGrid(Lista);
        SelecionarRegistroGrid;
      finally
        Lista.Free;
      end;
    end
    else
    begin
      FDMemTable.EmptyDataSet;
      RegistroSelecionado := 0;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar cliente por código: ' + E.Message);
  end;
end;

procedure TfrmCliente.PesquisarPorDescricao(const ADescricao: string);
begin
  try
    if Assigned(FListaClientes) then
      FListaClientes.Free;

    FListaClientes := FController.BuscarClientesPorNome(ADescricao);
    CarregarClientesNoGrid(FListaClientes);
    SelecionarRegistroGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar clientes por nome: ' + E.Message);
  end;
end;

procedure TfrmCliente.PreencherCampos;
begin
  if FClienteAtual <> nil then
  begin
    edtCodigo.Text := IntToStr(FClienteAtual.Codigo);
    edtNome.Text := FClienteAtual.Nome;
    edtCidade.Text := FClienteAtual.Cidade;
    edtUF.Text := FClienteAtual.UF;
  end;
end;

function TfrmCliente.ValidarCampos: Boolean;
var
  MsgErro: string;
begin
  Result := False;
  MsgErro := '';

  if Trim(edtCodigo.Text) = '' then
    MsgErro := 'Código é obrigatório'
  else if StrToIntDef(edtCodigo.Text, 0) <= 0 then
    MsgErro := 'Código deve ser um número maior que zero'
  else if Trim(edtNome.Text) = '' then
    MsgErro := 'Nome é obrigatório'
  else if Length(Trim(edtNome.Text)) < 3 then
    MsgErro := 'Nome deve ter pelo menos 3 caracteres'
  else if Trim(edtCidade.Text) = '' then
    MsgErro := 'Cidade é obrigatória'
  else if Trim(edtUF.Text) = '' then
    MsgErro := 'UF é obrigatória'
  else if Length(Trim(edtUF.Text)) <> 2 then
    MsgErro := 'UF deve ter exatamente 2 caracteres';
  
  if MsgErro <> '' then
  begin
    MessageDlg(MsgErro, mtWarning, [mbOK], 0);
    Result := False;
  end
  else
    Result := True;
end;

end.