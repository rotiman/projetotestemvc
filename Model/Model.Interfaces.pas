unit Model.Interfaces;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client;

type
  // Interface para entidade Cliente
  ICliente = interface
    ['{B8F5E2A1-4C3D-4E5F-8A9B-1C2D3E4F5A6B}']
    function GetCodigo: Integer;
    function GetNome: string;
    function GetCidade: string;
    function GetUF: string;
    procedure SetCodigo(const Value: Integer);
    procedure SetNome(const Value: string);
    procedure SetCidade(const Value: string);
    procedure SetUF(const Value: string);
    
    property Codigo: Integer read GetCodigo write SetCodigo;
    property Nome: string read GetNome write SetNome;
    property Cidade: string read GetCidade write SetCidade;
    property UF: string read GetUF write SetUF;
  end;

  // Interface para repositório de Cliente
  IClienteRepository = interface
    ['{C9A6B3D2-5E4F-4A8B-9C1D-2E3F4A5B6C7D}']
    function Inserir(const ACliente: ICliente): Boolean;
    function Alterar(const ACliente: ICliente): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function BuscarPorCodigo(const ACodigo: Integer): ICliente;
    function BuscarPorNome(const ANome: string): TList<ICliente>;
    function ListarTodos: TList<ICliente>;
    function Existe(const ACodigo: Integer): Boolean;
  end;

  // Interface para serviços de Cliente
  IClienteService = interface
    ['{D1B7C4E3-6F5A-4B9C-AD2E-3F4A5B6C7D8E}']
    function CriarCliente: ICliente;
    function SalvarCliente(const ACliente: ICliente): Boolean;
    function ExcluirCliente(const ACodigo: Integer): Boolean;
    function BuscarCliente(const ACodigo: Integer): ICliente;
    function BuscarClientesPorNome(const ANome: string): TList<ICliente>;
    function ListarClientes: TList<ICliente>;
    function ValidarCliente(const ACliente: ICliente): string;
  end;

  // Interface para conexão com banco de dados
  IConnection = interface
    ['{E2C8D5F4-7A6B-4C9D-BE3F-4A5B6C7D8E9F}']
    function IsConnected: Boolean;
    procedure Connect;
    procedure Disconnect;
    function ExecuteSQL(const ASQL: string): Boolean;
    function ExecuteQuery(const ASQL: string): Boolean;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
    function InTransaction: Boolean;
    function GetQuery: TFDQuery;
  end;

implementation

end.