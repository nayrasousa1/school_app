# 🏆 Desafio Escolar Caxiense

Quiz educacional gamificado para alunos do ensino fundamental de Caxias - MA.

## 📋 Pré-requisitos

- Flutter SDK >= 3.3.0
- Dart SDK >= 3.3.0
- Conta no Firebase (gratuita)

## 🚀 Configuração

### 1. Instalar dependências

```bash
flutter pub get
```

### 2. Configurar Firebase

Este projeto usa Firebase Authentication e Cloud Firestore.

**Opção A — FlutterFire CLI (recomendado):**

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=SEU_PROJETO_FIREBASE
```

Isso gera `lib/firebase_options.dart` automaticamente.

Depois, atualize `main.dart` para usar as opções geradas:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

**Opção B — Manual:**

1. Acesse [console.firebase.google.com](https://console.firebase.google.com)
2. Crie um projeto
3. Adicione um app Android/iOS
4. Baixe `google-services.json` (Android) ou `GoogleService-Info.plist` (iOS)
5. Coloque na pasta correta (`android/app/` ou `ios/Runner/`)

### 3. Regras do Firestore

No console do Firebase, configure as regras de segurança:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /schools/{schoolId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 4. Executar o app

```bash
flutter run
```

## 📁 Estrutura do Projeto

```
lib/
├── main.dart                 # Ponto de entrada + rotas
├── core/
│   └── theme/
│       └── app_theme.dart    # Tema visual e estilos
├── data/
│   └── question_bank.dart    # Banco de questões offline
├── models/
│   └── models.dart           # Modelos de dados
├── providers/
│   └── providers.dart        # Estado (Riverpod) + serviços
├── screens/
│   ├── auth_screen.dart      # Login e Cadastro
│   ├── home_screen.dart      # Tela principal
│   ├── level_select_screen.dart
│   ├── quiz_screen.dart      # Tela do quiz
│   ├── result_screen.dart    # Resultado + gamificação
│   └── ranking_medals_screen.dart
└── widgets/
    └── widgets.dart          # Componentes reutilizáveis
```

## 🎮 Funcionalidades

- ✅ Autenticação com usuário/senha (sem e-mail real)
- ✅ Quiz com timer por dificuldade
- ✅ Sistema de XP e níveis
- ✅ Sequência (streak) de dias
- ✅ Medalhas desbloqueáveis
- ✅ Ranking de escolas em tempo real
- ✅ Banco de questões offline (15 de Português + 15 de Matemática)
- ✅ Feedback explicativo por questão
- ✅ Confetes para boa performance

## 📦 Dependências principais

| Pacote | Versão | Uso |
|---|---|---|
| flutter_riverpod | ^2.5.1 | Gerenciamento de estado |
| firebase_core | ^3.6.0 | Firebase base |
| firebase_auth | ^5.3.1 | Autenticação |
| cloud_firestore | ^5.4.4 | Banco de dados |
| google_fonts | ^6.2.1 | Fonte Nunito |
| confetti | ^0.7.0 | Animação de confetes |
| percent_indicator | ^4.2.3 | Barras de progresso |
