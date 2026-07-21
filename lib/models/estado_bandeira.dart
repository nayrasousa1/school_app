enum Regiao { norte, nordeste, centroOeste, sudeste, sul }

enum Dificuldade { facil, medio, dificil }

class EstadoBandeira {
  final String nome;
  final String sigla;
  final String capital;
  final Regiao regiao;
  final String curiosidade;
  final String assetBandeira; // ex: 'assets/bandeiras/ma.png'

  const EstadoBandeira({
    required this.nome,
    required this.sigla,
    required this.capital,
    required this.regiao,
    required this.curiosidade,
    required this.assetBandeira,
  });

  String get regiaoNome {
    switch (regiao) {
      case Regiao.norte:
        return 'Norte';
      case Regiao.nordeste:
        return 'Nordeste';
      case Regiao.centroOeste:
        return 'Centro-Oeste';
      case Regiao.sudeste:
        return 'Sudeste';
      case Regiao.sul:
        return 'Sul';
    }
  }
}

/// Lista completa dos 26 estados + Distrito Federal.
/// Preencha `assetBandeira` com o caminho real depois de colocar os
/// arquivos baixados em assets/bandeiras/ (e declarar a pasta no pubspec.yaml).
const List<EstadoBandeira> kEstadosBrasileiros = [
  EstadoBandeira(
    nome: 'Acre',
    sigla: 'AC',
    capital: 'Rio Branco',
    regiao: Regiao.norte,
    curiosidade:
        'O Acre foi comprado da Bolívia em 1903, após um conflito conhecido como Revolução Acreana.',
    assetBandeira: 'assets/bandeiras/ac.png',
  ),
  EstadoBandeira(
    nome: 'Alagoas',
    sigla: 'AL',
    capital: 'Maceió',
    regiao: Regiao.nordeste,
    curiosidade:
        'Maceió é conhecida como o "Caribe brasileiro" por suas praias de águas claras.',
    assetBandeira: 'assets/bandeiras/al.png',
  ),
  EstadoBandeira(
    nome: 'Amapá',
    sigla: 'AP',
    capital: 'Macapá',
    regiao: Regiao.norte,
    curiosidade:
        'Macapá é cortada pela Linha do Equador, marcada por um monumento na cidade.',
    assetBandeira: 'assets/bandeiras/ap.png',
  ),
  EstadoBandeira(
    nome: 'Amazonas',
    sigla: 'AM',
    capital: 'Manaus',
    regiao: Regiao.norte,
    curiosidade:
        'É o maior estado brasileiro em área, quase do tamanho da Mongólia.',
    assetBandeira: 'assets/bandeiras/am.png',
  ),
  EstadoBandeira(
    nome: 'Bahia',
    sigla: 'BA',
    capital: 'Salvador',
    regiao: Regiao.nordeste,
    curiosidade:
        'Salvador foi a primeira capital do Brasil, entre 1549 e 1763.',
    assetBandeira: 'assets/bandeiras/ba.png',
  ),
  EstadoBandeira(
    nome: 'Ceará',
    sigla: 'CE',
    capital: 'Fortaleza',
    regiao: Regiao.nordeste,
    curiosidade:
        'O Ceará foi o primeiro estado a abolir a escravidão no Brasil, em 1884.',
    assetBandeira: 'assets/bandeiras/ce.png',
  ),
  EstadoBandeira(
    nome: 'Distrito Federal',
    sigla: 'DF',
    capital: 'Brasília',
    regiao: Regiao.centroOeste,
    curiosidade:
        'Brasília foi planejada por Lúcio Costa e Oscar Niemeyer e inaugurada em 1960.',
    assetBandeira: 'assets/bandeiras/df.png',
  ),
  EstadoBandeira(
    nome: 'Espírito Santo',
    sigla: 'ES',
    capital: 'Vitória',
    regiao: Regiao.sudeste,
    curiosidade:
        'Vitória é uma das poucas capitais brasileiras localizadas em uma ilha.',
    assetBandeira: 'assets/bandeiras/es.png',
  ),
  EstadoBandeira(
    nome: 'Goiás',
    sigla: 'GO',
    capital: 'Goiânia',
    regiao: Regiao.centroOeste,
    curiosidade:
        'Goiânia foi planejada nos anos 1930 como uma cidade "Art Déco".',
    assetBandeira: 'assets/bandeiras/go.png',
  ),
  EstadoBandeira(
    nome: 'Maranhão',
    sigla: 'MA',
    capital: 'São Luís',
    regiao: Regiao.nordeste,
    curiosidade: 'São Luís é a única capital brasileira fundada por franceses.',
    assetBandeira: 'assets/bandeiras/ma.png',
  ),
  EstadoBandeira(
    nome: 'Mato Grosso',
    sigla: 'MT',
    capital: 'Cuiabá',
    regiao: Regiao.centroOeste,
    curiosidade:
        'Cuiabá é considerada a capital brasileira mais próxima do centro geodésico da América do Sul.',
    assetBandeira: 'assets/bandeiras/mt.png',
  ),
  EstadoBandeira(
    nome: 'Mato Grosso do Sul',
    sigla: 'MS',
    capital: 'Campo Grande',
    regiao: Regiao.centroOeste,
    curiosidade:
        'O estado abriga grande parte do Pantanal, a maior planície alagável do mundo.',
    assetBandeira: 'assets/bandeiras/ms.png',
  ),
  EstadoBandeira(
    nome: 'Minas Gerais',
    sigla: 'MG',
    capital: 'Belo Horizonte',
    regiao: Regiao.sudeste,
    curiosidade:
        'Minas Gerais tem mais municípios do que qualquer outro estado brasileiro.',
    assetBandeira: 'assets/bandeiras/mg.png',
  ),
  EstadoBandeira(
    nome: 'Pará',
    sigla: 'PA',
    capital: 'Belém',
    regiao: Regiao.norte,
    curiosidade: 'Belém sediou a COP30 em 2025, a conferência do clima da ONU.',
    assetBandeira: 'assets/bandeiras/pa.png',
  ),
  EstadoBandeira(
    nome: 'Paraíba',
    sigla: 'PB',
    capital: 'João Pessoa',
    regiao: Regiao.nordeste,
    curiosidade:
        'João Pessoa tem a maior área de mata atlântica urbana do mundo, o Parque Arruda Câmara.',
    assetBandeira: 'assets/bandeiras/pb.png',
  ),
  EstadoBandeira(
    nome: 'Paraná',
    sigla: 'PR',
    capital: 'Curitiba',
    regiao: Regiao.sul,
    curiosidade:
        'Curitiba é referência mundial em planejamento urbano e transporte público.',
    assetBandeira: 'assets/bandeiras/pr.png',
  ),
  EstadoBandeira(
    nome: 'Pernambuco',
    sigla: 'PE',
    capital: 'Recife',
    regiao: Regiao.nordeste,
    curiosidade:
        'Recife é cortada por rios e pontes, sendo apelidada de "Veneza brasileira".',
    assetBandeira: 'assets/bandeiras/pe.png',
  ),
  EstadoBandeira(
    nome: 'Piauí',
    sigla: 'PI',
    capital: 'Teresina',
    regiao: Regiao.nordeste,
    curiosidade:
        'O Piauí abriga a Serra da Capivara, com um dos mais importantes sítios arqueológicos das Américas.',
    assetBandeira: 'assets/bandeiras/pi.png',
  ),
  EstadoBandeira(
    nome: 'Rio de Janeiro',
    sigla: 'RJ',
    capital: 'Rio de Janeiro',
    regiao: Regiao.sudeste,
    curiosidade: 'A cidade do Rio foi capital do Brasil entre 1763 e 1960.',
    assetBandeira: 'assets/bandeiras/rj.png',
  ),
  EstadoBandeira(
    nome: 'Rio Grande do Norte',
    sigla: 'RN',
    capital: 'Natal',
    regiao: Regiao.nordeste,
    curiosidade:
        'Natal é uma das capitais mais próximas da Europa e da África, no "bico" do Brasil.',
    assetBandeira: 'assets/bandeiras/rn.png',
  ),
  EstadoBandeira(
    nome: 'Rio Grande do Sul',
    sigla: 'RS',
    capital: 'Porto Alegre',
    regiao: Regiao.sul,
    curiosidade:
        'O Rio Grande do Sul tem forte tradição gaúcha, com churrasco e chimarrão como símbolos culturais.',
    assetBandeira: 'assets/bandeiras/rs.png',
  ),
  EstadoBandeira(
    nome: 'Rondônia',
    sigla: 'RO',
    capital: 'Porto Velho',
    regiao: Regiao.norte,
    curiosidade: 'O nome do estado é uma homenagem ao marechal Cândido Rondon.',
    assetBandeira: 'assets/bandeiras/ro.png',
  ),
  EstadoBandeira(
    nome: 'Roraima',
    sigla: 'RR',
    capital: 'Boa Vista',
    regiao: Regiao.norte,
    curiosidade:
        'Roraima é o estado mais ao norte do Brasil e abriga o Monte Roraima.',
    assetBandeira: 'assets/bandeiras/rr.png',
  ),
  EstadoBandeira(
    nome: 'Santa Catarina',
    sigla: 'SC',
    capital: 'Florianópolis',
    regiao: Regiao.sul,
    curiosidade:
        'Florianópolis fica em uma ilha e é famosa por suas mais de 40 praias.',
    assetBandeira: 'assets/bandeiras/sc.png',
  ),
  EstadoBandeira(
    nome: 'São Paulo',
    sigla: 'SP',
    capital: 'São Paulo',
    regiao: Regiao.sudeste,
    curiosidade:
        'São Paulo é a cidade mais populosa do Brasil e do hemisfério sul.',
    assetBandeira: 'assets/bandeiras/sp.png',
  ),
  EstadoBandeira(
    nome: 'Sergipe',
    sigla: 'SE',
    capital: 'Aracaju',
    regiao: Regiao.nordeste,
    curiosidade: 'Sergipe é o menor estado brasileiro em área territorial.',
    assetBandeira: 'assets/bandeiras/se.png',
  ),
  EstadoBandeira(
    nome: 'Tocantins',
    sigla: 'TO',
    capital: 'Palmas',
    regiao: Regiao.norte,
    curiosidade: 'Tocantins é o estado mais novo do Brasil, criado em 1988.',
    assetBandeira: 'assets/bandeiras/to.png',
  ),
];
