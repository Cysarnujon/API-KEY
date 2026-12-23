# API Key Manager — Secure Local Vault

App Android (Flutter) para guardar suas chaves de API num **cofre local
seguro**, direto no aparelho. Visual escuro inspirado no mockup:
fundo quase preto azulado, cards arredondados, acento azul-ciano,
busca de provedores, contador de chaves e barra inferior
**Keys / Cloud / Security / Settings**.

> **Nenhuma chave sai do aparelho.** Não há conta, servidor ou
> sincronização em nuvem nesta versão — a aba Cloud diz isso com
> todas as letras, e o resumo mostra "Somente local".

## Funcionalidades

- **Cofre com PIN**: na primeira abertura você define um PIN
  (4 a 6 dígitos); nas seguintes, digita para desbloquear.
  O PIN é guardado apenas como hash com salt.
- **CRUD completo de chaves**: adicionar, editar e excluir
  (com confirmação). Campos: provedor, rótulo/descrição, chave,
  categoria, data de expiração opcional e notas opcionais.
- **Modelos de provedores** (OpenAI, Anthropic, Google/Gemini, AWS,
  GitHub, Stripe, Groq, OpenRouter, xAI, Supabase, Firebase) com
  categoria e prefixo esperado — o app avisa se a chave colada não
  começa com o prefixo típico do provedor. O cofre começa **vazio**,
  sem nenhuma chave de exemplo.
- **Busca** por provedor/rótulo/categoria e **filtro por categoria**
  (AI, Cloud, Dev, Payments, Outros).
- **Chave mascarada** (ex.: `sk-proj-...8xR9`), com botões de
  **copiar** e **mostrar/ocultar** por item.
- **Aviso de expiração**: selo "Warning / Expiring soon" quando a
  chave expira em até 30 dias, e estado "Vencida" depois da data.
- **Aba Security**: bloquear agora, trocar PIN e apagar todas as
  chaves (confirmação forte, digitando `APAGAR`).
- **Aba Cloud**: informativa — sincronização ainda não ativa.
- **Aba Settings**: informações do app, tema escuro, explicação do
  cofre local e **verificação de atualização** por dentro do app.

## Como a tela se parece

- Topo com cadeado, "API Key Manager" e subtítulo "Secure Local Vault".
- Campo de busca "Search providers...".
- Card de resumo com o número de chaves, "Keys Stored • Somente local"
  e botão ciano **+ Add New Key**.
- Lista de cards por provedor: avatar colorido com a inicial, nome,
  rótulo, tag de categoria, chave mascarada com copiar/mostrar,
  "Status: Ativa • Criada em dd/mm/aaaa" e selo de expiração.
- Barra inferior com Keys, Cloud, Security e Settings.

## Segurança

- As chaves são guardadas com
  [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage),
  que no Android usa o **Android Keystore** (criptografia do sistema).
- O PIN nunca é salvo em texto puro: só **hash SHA-256 com salt**
  aleatório, também no armazenamento seguro.
- Nenhuma chave é enviada para a internet, para este repositório
  ou para qualquer servidor. O código não contém nenhuma chave
  real nem de exemplo. O único acesso à rede é a verificação de
  atualização, que só **lê** o `version.json` público do GitHub
  quando você toca em "Verificar atualização".
- Apagar o app ou os dados dele apaga o cofre junto. Guarde uma
  cópia das chaves importantes em outro local seguro.
- Excluir uma chave aqui **não** a revoga no provedor — revogue no
  painel do provedor se ela vazou.

## Como rodar

Pré-requisitos: [Flutter](https://docs.flutter.dev/get-started/install)
estável instalado e um aparelho/emulador Android.

Os arquivos binários do scaffold Android (gradle wrapper, ícones)
não ficam neste repositório. Na primeira vez, regenere-os sem tocar
no código do app:

```bash
# 1. Gere um scaffold temporário e copie só o que falta em android/
flutter create --platforms=android --org com.cysarnujon \
  --project-name api_key_manager /tmp/scaffold
cp -rn /tmp/scaffold/android/. android/   # -n: não sobrescreve nada

# 2. Instale as dependências e rode
flutter pub get
flutter run
```

> O passo 1 é necessário porque `gradle-wrapper.jar` e os ícones
> (`@mipmap/ic_launcher`) são binários. O workflow do GitHub Actions
> faz esse mesmo processo automaticamente a cada build.

## Como gerar o APK

Localmente:

```bash
flutter build apk --release
# APK em build/app/outputs/flutter-apk/app-release.apk
```

Pelo GitHub: cada push na `main` (e cada PR) roda o workflow
[`.github/workflows/build.yml`](.github/workflows/build.yml), que
instala o Flutter estável, regenera o scaffold Android ausente,
roda `flutter analyze` e `flutter test`, gera o APK release e o
publica como **artifact** (`api-key-manager-apk`) na aba Actions.

> O build release usa a assinatura de debug (padrão do template
> Flutter). Para publicar na Play Store, crie sua própria keystore
> e configure `signingConfig` em `android/app/build.gradle.kts` —
> nunca versione a keystore nem as senhas (já estão no `.gitignore`).

## Atualizações

O app se atualiza por dentro: em **Settings → Atualizações →
Verificar atualização**, ele consulta o arquivo
[`version.json`](version.json) na raiz deste repositório e, se
houver versão mais nova, mostra as novidades e abre o download do
APK mais recente. É só instalar por cima — o cofre e as chaves
continuam intactos.

Para isso funcionar de ponta a ponta, o workflow precisa de duas
coisas (já preparadas no `build.yml` atualizado):

1. **versionCode sempre crescente** — o build usa
   `--build-number` derivado do número da execução do Actions.
   Sem isso, todo APK sai com o mesmo versionCode e o Android não
   reconhece a instalação como atualização.
2. **Release do GitHub com o APK** — cada push na `main` publica
   uma Release com `app-release.apk` anexado, que é o endereço que
   o `version.json` aponta
   (`releases/latest/download/app-release.apk`).

> ⚠️ **Passo manual pendente:** a integração do GitHub não consegue
> enviar arquivos de workflow, então o `build.yml` atualizado
> precisa ser colado manualmente em `.github/workflows/build.yml`
> (substituindo o atual). Sem isso, o app até verifica a versão,
> mas o link de download da Release ainda não existe.

Ao lançar uma versão nova, atualize juntos: `version:` no
`pubspec.yaml`, as constantes `kAppVersion`/`kAppBuild` em
`lib/services/update_service.dart` e o `version.json`.

## Estrutura do projeto

```
lib/
  main.dart                  # app + portão de bloqueio por PIN
  theme/app_theme.dart       # tema escuro (mockup)
  models/
    api_key_entry.dart       # modelo da chave, máscara, expiração
    provider_template.dart   # modelos de provedores conhecidos
  services/
    vault_service.dart       # cofre: secure storage + PIN (hash/salt)
    update_service.dart      # versão atual + checagem de atualização
  screens/
    lock_screen.dart         # definir/desbloquear PIN
    home_screen.dart         # barra inferior + aba Keys
    key_form_screen.dart     # adicionar/editar chave
    cloud_screen.dart        # aba Cloud (informativa)
    security_screen.dart     # bloquear, trocar PIN, apagar tudo
    settings_screen.dart     # sobre o app e o cofre
  widgets/
    key_card.dart            # card de uma chave
test/
  api_key_entry_test.dart    # máscara, expiração, JSON, templates
  update_service_test.dart   # comparação de versões/manifesto
version.json                 # manifesto consultado pelo app
android/                     # scaffold Android (applicationId
                             # com.cysarnujon.api_key_manager)
.github/workflows/build.yml  # CI: analyze + test + APK
```

## Próximos passos (ideias)

- Desbloqueio por biometria (impressão digital) além do PIN.
- Bloqueio automático ao sair do app / após inatividade.
- Exportar/importar backup criptografado do cofre (arquivo local).
- Sincronização opcional com criptografia de ponta a ponta.
- Assinatura própria para publicar na Play Store.
- Ícone do app personalizado (cadeado ciano sobre fundo escuro).
