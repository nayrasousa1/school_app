// ─────────────────────────────────────────────
//  BANCO DE QUESTÕES — Desafio Escolar Caxiense
//  Arquivo separado para evitar dependência circular com main.dart
// ─────────────────────────────────────────────

import '../models/models.dart';

class QuestionBank {
  const QuestionBank._();

  static List<Question> get all => [..._port, ..._math,..._geo,];

  static List<Question> forSubjectAndDifficulty(
    Subject subject,
    Difficulty difficulty,
  ) {
    final filtered = all
        .where((q) => q.subject == subject && q.difficulty == difficulty)
        .toList();
    filtered.shuffle();
    return filtered;
  }

  // ── PORTUGUÊS ──────────────────────────────────────────────────

  static const List<Question> _port = [
    // FÁCIL
    Question(
      id: 'p_e_01',
      subject: Subject.portugues,
      difficulty: Difficulty.facil,
      text: 'Qual é o plural correto de "pão"?',
      options: ['pãos', 'pães', 'paes', 'pões'],
      correctIndex: 1,
      explanation:
          'O plural de "pão" é "pães". Palavras terminadas em -ão podem formar plural em -ões, -ães ou -ãos.',
    ),
    Question(
      id: 'p_e_02',
      subject: Subject.portugues,
      difficulty: Difficulty.facil,
      text: 'Qual das palavras abaixo é um substantivo?',
      options: ['correr', 'bonito', 'casa', 'rapidamente'],
      correctIndex: 2,
      explanation:
          '"Casa" é um substantivo — nomeia um lugar. "Correr" é verbo, "bonito" é adjetivo, "rapidamente" é advérbio.',
    ),
    Question(
      id: 'p_e_03',
      subject: Subject.portugues,
      difficulty: Difficulty.facil,
      text: 'O que é a sílaba tônica de uma palavra?',
      options: [
        'A sílaba mais longa',
        'A sílaba pronunciada com mais força',
        'A última sílaba',
        'A primeira sílaba'
      ],
      correctIndex: 1,
      explanation:
          'A sílaba tônica é aquela pronunciada com maior intensidade de voz.',
    ),
    Question(
      id: 'p_e_04',
      subject: Subject.portugues,
      difficulty: Difficulty.facil,
      text: 'Qual frase usa a vírgula corretamente?',
      options: [
        'João, foi ao mercado.',
        'Ela, correu muito.',
        'Comprei leite, pão e queijo.',
        'O cachorro, latiu.'
      ],
      correctIndex: 2,
      explanation:
          'Usamos a vírgula para separar itens de uma enumeração: "leite, pão e queijo".',
    ),
    Question(
      id: 'p_e_05',
      subject: Subject.portugues,
      difficulty: Difficulty.facil,
      text: 'O antônimo (palavra de sentido contrário) de "feliz" é:',
      options: ['alegre', 'contente', 'triste', 'animado'],
      correctIndex: 2,
      explanation: '"Triste" é o antônimo de "feliz", pois tem sentido oposto.',
    ),

    // MÉDIO
    Question(
      id: 'p_m_01',
      subject: Subject.portugues,
      difficulty: Difficulty.medio,
      text: 'Em "O menino que estuda aprende muito", qual é o sujeito?',
      options: ['aprende muito', 'estuda', 'O menino', 'O menino que estuda'],
      correctIndex: 3,
      explanation:
          'O sujeito é "O menino que estuda" — inclui toda a parte que indica quem pratica a ação.',
    ),
    Question(
      id: 'p_m_02',
      subject: Subject.portugues,
      difficulty: Difficulty.medio,
      text:
          'Qual figura de linguagem está presente em "Suas mãos são de gelo"?',
      options: ['Hipérbole', 'Metáfora', 'Antítese', 'Metonímia'],
      correctIndex: 1,
      explanation:
          'Metáfora: comparação implícita (sem "como"). Mãos geladas = frias como gelo.',
    ),
    Question(
      id: 'p_m_03',
      subject: Subject.portugues,
      difficulty: Difficulty.medio,
      text: 'Em "O céu estava nublado", identifique o adjetivo.',
      options: ['O', 'céu', 'estava', 'nublado'],
      correctIndex: 3,
      explanation: '"Nublado" é adjetivo — qualifica o substantivo "céu".',
    ),
    Question(
      id: 'p_m_04',
      subject: Subject.portugues,
      difficulty: Difficulty.medio,
      text: 'Em "Ela chegou cedo", a palavra "cedo" é um(a):',
      options: ['Adjetivo', 'Substantivo', 'Advérbio', 'Pronome'],
      correctIndex: 2,
      explanation: '"Cedo" é advérbio de tempo — modifica o verbo "chegou".',
    ),
    Question(
      id: 'p_m_05',
      subject: Subject.portugues,
      difficulty: Difficulty.medio,
      text: 'Qual é o sinônimo de "aborrecido"?',
      options: ['animado', 'empolgado', 'entediado', 'alegre'],
      correctIndex: 2,
      explanation:
          '"Entediado" e "aborrecido" são sinônimos — têm sentido equivalente.',
    ),

    // DIFÍCIL
    Question(
      id: 'p_d_01',
      subject: Subject.portugues,
      difficulty: Difficulty.dificil,
      text: 'Qual alternativa está correta quanto à regência verbal?',
      options: [
        'Obedeci as regras.',
        'Obedeci às regras.',
        'Obedeci de regras.',
        'Obedeci por regras.'
      ],
      correctIndex: 1,
      explanation:
          'O verbo "obedecer" é transitivo indireto e rege a preposição "a": obedecer a algo/alguém.',
    ),
    Question(
      id: 'p_d_02',
      subject: Subject.portugues,
      difficulty: Difficulty.dificil,
      text:
          'Em "Minha mãe, que é professora, leciona há 20 anos", a oração "que é professora" é:',
      options: [
        'Oração adjetiva restritiva',
        'Oração adjetiva explicativa',
        'Oração substantiva objetiva',
        'Oração adverbial causal'
      ],
      correctIndex: 1,
      explanation:
          'Entre vírgulas, a oração adjetiva é explicativa — acrescenta informação sem restringir o sentido.',
    ),
    Question(
      id: 'p_d_03',
      subject: Subject.portugues,
      difficulty: Difficulty.dificil,
      text: 'Em qual frase o uso da crase é obrigatório?',
      options: [
        'Fui a escola ontem.',
        'Fui à escola ontem.',
        'Entreguei a ele.',
        'Respondeu a pergunta.'
      ],
      correctIndex: 1,
      explanation:
          'Crase = preposição "a" + artigo definido feminino "a". "Escola" é feminino e aceita artigo, logo: à escola.',
    ),
    Question(
      id: 'p_d_04',
      subject: Subject.portugues,
      difficulty: Difficulty.dificil,
      text: 'O processo de formação da palavra "infelizmente" é:',
      options: [
        'Derivação prefixal',
        'Composição',
        'Derivação sufixal',
        'Derivação parassintética'
      ],
      correctIndex: 3,
      explanation:
          'Parassíntese: adição simultânea de prefixo (in-) e sufixo (-mente) a um radical.',
    ),
    Question(
      id: 'p_d_05',
      subject: Subject.portugues,
      difficulty: Difficulty.dificil,
      text: 'Em qual alternativa há zeugma?',
      options: [
        'Ela canta, ele dança.',
        'Pedro gosta de futebol; Ana, de dança.',
        'O vento sopra e a chuva cai.',
        'Eles chegaram cedo demais.'
      ],
      correctIndex: 1,
      explanation:
          'Zeugma: omissão de um termo já expresso. Em "Ana, de dança", o verbo "gosta" foi omitido.',
    ),
  ];

  // ── MATEMÁTICA ─────────────────────────────────────────────────

  static const List<Question> _math = [
    // FÁCIL
    Question(
      id: 'm_e_01',
      subject: Subject.matematica,
      difficulty: Difficulty.facil,
      text: 'Quanto é 15 × 8?',
      options: ['110', '120', '125', '130'],
      correctIndex: 1,
      explanation: '15 × 8 = 120. Dica: 10×8 = 80, 5×8 = 40, total = 120.',
    ),
    Question(
      id: 'm_e_02',
      subject: Subject.matematica,
      difficulty: Difficulty.facil,
      text: 'Qual é a metade de 340?',
      options: ['160', '170', '175', '180'],
      correctIndex: 1,
      explanation: '340 ÷ 2 = 170.',
    ),
    Question(
      id: 'm_e_03',
      subject: Subject.matematica,
      difficulty: Difficulty.facil,
      text: 'Um triângulo tem quantos lados?',
      options: ['2', '3', '4', '5'],
      correctIndex: 1,
      explanation:
          'Todo triângulo tem exatamente 3 lados e 3 ângulos internos.',
    ),
    Question(
      id: 'm_e_04',
      subject: Subject.matematica,
      difficulty: Difficulty.facil,
      text: 'Qual fração é equivalente a 1/2?',
      options: ['2/6', '3/6', '4/6', '5/6'],
      correctIndex: 1,
      explanation: '3/6 = 1/2 porque 3 ÷ 3 = 1 e 6 ÷ 3 = 2.',
    ),
    Question(
      id: 'm_e_05',
      subject: Subject.matematica,
      difficulty: Difficulty.facil,
      text: 'João tem 24 figurinhas e dá 1/3 delas. Quantas sobraram?',
      options: ['6', '8', '12', '16'],
      correctIndex: 3,
      explanation: '1/3 de 24 = 8. Sobraram 24 − 8 = 16 figurinhas.',
    ),

    // MÉDIO
    Question(
      id: 'm_m_01',
      subject: Subject.matematica,
      difficulty: Difficulty.medio,
      text: 'Qual é o MMC de 4 e 6?',
      options: ['8', '12', '16', '24'],
      correctIndex: 1,
      explanation:
          'Múltiplos de 4: 4, 8, 12... Múltiplos de 6: 6, 12... O menor comum é 12.',
    ),
    Question(
      id: 'm_m_02',
      subject: Subject.matematica,
      difficulty: Difficulty.medio,
      text: 'Um retângulo tem base 8 cm e altura 5 cm. Qual é sua área?',
      options: ['26 cm²', '40 cm²', '13 cm²', '45 cm²'],
      correctIndex: 1,
      explanation: 'Área do retângulo = base × altura = 8 × 5 = 40 cm².',
    ),
    Question(
      id: 'm_m_03',
      subject: Subject.matematica,
      difficulty: Difficulty.medio,
      text: 'Qual é o valor de 3² + 4²?',
      options: ['14', '24', '25', '49'],
      correctIndex: 2,
      explanation: '3² = 9 e 4² = 16. 9 + 16 = 25.',
    ),
    Question(
      id: 'm_m_04',
      subject: Subject.matematica,
      difficulty: Difficulty.medio,
      text: 'Numa turma de 30 alunos, 40% são meninos. Quantas são meninas?',
      options: ['10', '12', '18', '20'],
      correctIndex: 2,
      explanation: '40% de 30 = 12 meninos. Meninas = 30 − 12 = 18.',
    ),
    Question(
      id: 'm_m_05',
      subject: Subject.matematica,
      difficulty: Difficulty.medio,
      text: 'Qual é o perímetro de um quadrado de lado 7 cm?',
      options: ['14 cm', '21 cm', '28 cm', '49 cm'],
      correctIndex: 2,
      explanation: 'Perímetro do quadrado = 4 × lado = 4 × 7 = 28 cm.',
    ),

    // DIFÍCIL
    Question(
      id: 'm_d_01',
      subject: Subject.matematica,
      difficulty: Difficulty.dificil,
      text: 'Se 3x − 7 = 11, qual é o valor de x?',
      options: ['4', '5', '6', '7'],
      correctIndex: 2,
      explanation: '3x = 11 + 7 = 18 → x = 18 ÷ 3 = 6.',
    ),
    Question(
      id: 'm_d_02',
      subject: Subject.matematica,
      difficulty: Difficulty.dificil,
      text: 'Qual é a raiz quadrada de 169?',
      options: ['11', '12', '13', '14'],
      correctIndex: 2,
      explanation: '13 × 13 = 169, portanto √169 = 13.',
    ),
    Question(
      id: 'm_d_03',
      subject: Subject.matematica,
      difficulty: Difficulty.dificil,
      text: 'Um carro percorre 240 km em 3 horas. Qual é a velocidade média?',
      options: ['60 km/h', '70 km/h', '80 km/h', '90 km/h'],
      correctIndex: 2,
      explanation: 'Velocidade = distância ÷ tempo = 240 ÷ 3 = 80 km/h.',
    ),
    Question(
      id: 'm_d_04',
      subject: Subject.matematica,
      difficulty: Difficulty.dificil,
      text: 'Qual é a área de um triângulo com base 10 cm e altura 6 cm?',
      options: ['30 cm²', '40 cm²', '50 cm²', '60 cm²'],
      correctIndex: 0,
      explanation: 'Área = (base × altura) / 2 = (10 × 6) / 2 = 30 cm².',
    ),
    Question(
      id: 'm_d_05',
      subject: Subject.matematica,
      difficulty: Difficulty.dificil,
      text: 'Em uma PA, o 1º termo é 3 e a razão é 5. Qual é o 5º termo?',
      options: ['18', '20', '23', '25'],
      correctIndex: 2,
      explanation: 'a₅ = a₁ + (n−1)·r = 3 + 4×5 = 3 + 20 = 23.',
    ),
  ];
  // ── GEOGRAFIA ─────────────────────────────────────────────────

  static const List<Question> _geo = [
    // FÁCIL
    Question(
      id: 'g_f_01',
      subject: Subject.geografia,
      difficulty: Difficulty.facil,
      text: 'Qual é a capital do Brasil?',
      options: ['Rio de Janeiro', 'Brasília', 'São Paulo', 'Salvador'],
      correctIndex: 1,
      explanation: 'Brasília é a capital do Brasil desde 1960.',
    ),

    Question(
      id: 'g_f_02',
      subject: Subject.geografia,
      difficulty: Difficulty.facil,
      text: 'Qual é o maior estado brasileiro em extensão territorial?',
      options: ['Amazonas', 'Pará', 'Mato Grosso', 'Bahia'],
      correctIndex: 0,
      explanation: 'O Amazonas é o maior estado do Brasil em área.',
    ),

    Question(
      id: 'g_f_03',
      subject: Subject.geografia,
      difficulty: Difficulty.facil,
      text: 'Qual é o maior oceano do planeta?',
      options: ['Atlântico', 'Índico', 'Pacífico', 'Ártico'],
      correctIndex: 2,
      explanation: 'O Oceano Pacífico é o maior do planeta.',
    ),

    Question(
      id: 'g_f_04',
      subject: Subject.geografia,
      difficulty: Difficulty.facil,
      text: 'Qual é o rio mais extenso do mundo?',
      options: ['Rio Amazonas', 'Rio Nilo', 'Rio Paraná', 'Rio São Francisco'],
      correctIndex: 0,
      explanation: 'O Rio Amazonas é considerado o mais extenso do mundo.',
    ),

    Question(
      id: 'g_f_05',
      subject: Subject.geografia,
      difficulty: Difficulty.facil,
      text: 'Quantos continentes existem atualmente?',
      options: ['5', '6', '7', '8'],
      correctIndex: 2,
      explanation: 'O modelo mais utilizado considera sete continentes.',
    ),

    // MÉDIO
    Question(
      id: 'g_m_01',
      subject: Subject.geografia,
      difficulty: Difficulty.medio,
      text: 'Qual é o maior bioma brasileiro?',
      options: ['Caatinga', 'Pantanal', 'Amazônia', 'Pampa'],
      correctIndex: 2,
      explanation: 'A Amazônia é o maior bioma do Brasil.',
    ),

    Question(
      id: 'g_m_02',
      subject: Subject.geografia,
      difficulty: Difficulty.medio,
      text: 'O relevo predominante no Brasil é formado principalmente por:',
      options: ['Montanhas', 'Planaltos e planícies', 'Vulcões', 'Geleiras'],
      correctIndex: 1,
      explanation:
          'O território brasileiro possui predominância de planaltos e planícies.',
    ),

    Question(
      id: 'g_m_03',
      subject: Subject.geografia,
      difficulty: Difficulty.medio,
      text: 'Qual é o clima predominante na Região Norte do Brasil?',
      options: ['Semiárido', 'Equatorial', 'Subtropical', 'Temperado'],
      correctIndex: 1,
      explanation: 'Na Região Norte predomina o clima equatorial.',
    ),

    Question(
      id: 'g_m_04',
      subject: Subject.geografia,
      difficulty: Difficulty.medio,
      text: 'Qual é o principal gás responsável pelo efeito estufa?',
      options: ['Oxigênio', 'Nitrogênio', 'Gás Carbônico (CO₂)', 'Hidrogênio'],
      correctIndex: 2,
      explanation:
          'O dióxido de carbono (CO₂) é um dos principais gases do efeito estufa.',
    ),

    Question(
      id: 'g_m_05',
      subject: Subject.geografia,
      difficulty: Difficulty.medio,
      text: 'Qual destes estados pertence à Região Nordeste?',
      options: ['Paraná', 'Maranhão', 'Rondônia', 'Goiás'],
      correctIndex: 1,
      explanation: 'O Maranhão faz parte da Região Nordeste.',
    ),

    // DIFÍCIL
    Question(
      id: 'g_d_01',
      subject: Subject.geografia,
      difficulty: Difficulty.dificil,
      text: 'As placas tectônicas são responsáveis principalmente por:',
      options: [
        'Movimento das marés',
        'Terremotos e vulcanismo',
        'Mudanças climáticas',
        'Formação das nuvens'
      ],
      correctIndex: 1,
      explanation: 'O movimento das placas provoca terremotos e vulcões.',
    ),

    Question(
      id: 'g_d_02',
      subject: Subject.geografia,
      difficulty: Difficulty.dificil,
      text:
          'O processo de desgaste das rochas pela ação da água, vento e temperatura chama-se:',
      options: ['Sedimentação', 'Intemperismo', 'Vulcanismo', 'Tectonismo'],
      correctIndex: 1,
      explanation:
          'Intemperismo é o conjunto de processos que desgastam as rochas.',
    ),

    Question(
      id: 'g_d_03',
      subject: Subject.geografia,
      difficulty: Difficulty.dificil,
      text: 'Qual é a camada mais externa da Terra?',
      options: ['Núcleo', 'Manto', 'Crosta', 'Astenosfera'],
      correctIndex: 2,
      explanation: 'A crosta terrestre é a camada mais externa do planeta.',
    ),

    Question(
      id: 'g_d_04',
      subject: Subject.geografia,
      difficulty: Difficulty.dificil,
      text: 'O movimento de rotação da Terra dura aproximadamente:',
      options: ['12 horas', '24 horas', '30 dias', '365 dias'],
      correctIndex: 1,
      explanation: 'A rotação terrestre ocorre em aproximadamente 24 horas.',
    ),

    Question(
      id: 'g_d_05',
      subject: Subject.geografia,
      difficulty: Difficulty.dificil,
      text:
          'Qual processo é responsável pela formação das rochas sedimentares?',
      options: [
        'Solidificação do magma',
        'Metamorfismo',
        'Acúmulo e compactação de sedimentos',
        'Derretimento das rochas'
      ],
      correctIndex: 2,
      explanation:
          'As rochas sedimentares formam-se pelo acúmulo, compactação e cimentação de sedimentos.',
    ),
  ];
}
