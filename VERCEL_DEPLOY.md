# Deploy no Vercel - Guia Completo

Este projeto foi convertido para deploy no Vercel com **limitações de persistência** (veja seção crítica abaixo). Siga os passos:

## 🚀 Deploy Rápido

### 1. Conectar ao Vercel

1. Acesse [vercel.com](https://vercel.com)
2. Clique em "New Project"
3. Importe este repositório do GitHub
4. O Vercel detectará automaticamente as configurações

### 2. Configurar Variáveis de Ambiente

No painel do Vercel, adicione as seguintes variáveis de ambiente:

#### Obrigatórias:
```
JWT_SECRET=seu-jwt-secret-seguro-aqui
```

#### Opcionais (para Google Calendar):
```
GOOGLE_CLIENT_ID=seu_google_client_id
GOOGLE_CLIENT_SECRET=seu_google_client_secret
GOOGLE_REFRESH_TOKEN=seu_google_refresh_token
```

#### Opcionais (personalização):
```
CLIENT_LOGIN_EMAIL=admin@empresa.com
CLIENT_USER_NAME=Administrador
CLIENT_COMPANY_NAME=Sua Empresa
CLIENT_COMPANY_EMAIL=contato@empresa.com
CLIENT_PLAN_TYPE=pro
```

### 3. Deploy

Clique em "Deploy" - o Vercel irá:
1. Instalar dependências
2. Compilar o projeto com Vite
3. Configurar as Serverless Functions
4. Publicar sua aplicação

## 📁 Estrutura para Vercel

```
/
├── api/                    # Serverless Functions
│   ├── auth/
│   │   ├── login.ts       # POST /api/auth/login
│   │   └── validate.ts    # GET /api/auth/validate
│   ├── dashboard-data.ts  # GET /api/dashboard-data
│   ├── calendar-events.ts # GET /api/calendar-events
│   ├── credentials/       # Endpoints de credenciais
│   ├── workspace/         # Endpoints de workspace
│   └── automation/        # Endpoints de automação
├── src/                   # Frontend React
├── dist/                  # Build do frontend (gerado)
├── vercel.json           # Configuração do Vercel
└── .env.example          # Exemplo de variáveis

```

## 🔧 Configurações Importantes

### vercel.json
- Framework: Vite
- Build Command: `npm run build`
- Output Directory: `dist`
- Rewrites configurados para SPA
- CORS habilitado para API routes

### API Routes (Serverless Functions)
Todas as rotas do backend foram convertidas para Serverless Functions do Vercel:

**Autenticação:**
- `POST /api/auth/login` - Login de usuários
- `GET /api/auth/validate` - Validação de token

**Dashboard:**
- `GET /api/dashboard-data` - Dados do dashboard
- `GET /api/calendar-events` - Eventos do calendário

**Workspace:**
- `GET /api/workspace/load` - Carregar workspace
- `POST /api/workspace/save` - Salvar workspace

**Automação:**
- `GET /api/automation/status` - Status da automação

**Credenciais:**
- `GET /api/credentials` - Listar credenciais
- Outros endpoints de credenciais

## 🎯 Matriz de Funcionalidades no Vercel

| Funcionalidade | Status | Requisitos |
|---------------|--------|-----------|
| **Dashboard Executivo** | ✅ Funciona | Credenciais em env vars |
| **Autenticação JWT** | ✅ Funciona | JWT_SECRET em env vars |
| **Google Calendar** | ✅ Funciona | GOOGLE_* keys em env vars |
| **Workspace Notion-style** | ⚠️ Parcial | Requer Supabase + env vars |
| **Análises e Métricas** | ✅ Funciona | Supabase configurado |
| **Multi-tenancy** | ❌ Limitado | Requer Vercel KV ou tabela credentials |
| **Config via UI** | ❌ Não funciona | Requer Vercel KV |
| **Tema Dark Premium** | ✅ Funciona | Nenhum |

### Legenda:
- ✅ **Funciona**: Totalmente operacional com env vars
- ⚠️ **Parcial**: Funciona mas com limitações
- ❌ **Não funciona**: Requer implementação adicional (KV/Supabase table)

## 🔐 Segurança

- JWT tokens para autenticação
- CORS configurado corretamente
- Variáveis de ambiente seguras
- Serverless Functions isoladas

## 📊 Performance

- Frontend estático servido via CDN
- API routes serverless com cold start ~500ms
- Cache otimizado para assets estáticos
- Compressão automática

## 💾 Persistência de Dados no Vercel

### ⚠️ CRÍTICO: Limitações Serverless do Vercel

No Vercel, as Serverless Functions são **stateless** - a memória é reiniciada a cada invocação. Isso impacta diretamente a funcionalidade:

### ❌ Não Funciona no Vercel (sem modificações)
1. **Configuração de credenciais via interface do dashboard** - Dados perdidos no próximo request
2. **Workspace sem Supabase configurado** - Sem persistência = dados vazios
3. **Credenciais dinâmicas por tenant** - Map em memória não persiste

### ✅ Funciona no Vercel (com configuração correta)
1. **Dashboard e Analytics** - Com credenciais em env vars
2. **Google Calendar** - Com GOOGLE_CLIENT_ID/SECRET em env vars
3. **Workspace** - Com Supabase configurado em env vars

### Configuração Mínima Obrigatória

Configure estas variáveis de ambiente no Vercel:

```bash
# JWT (obrigatório para autenticação)
JWT_SECRET=seu-secret-super-seguro

# Supabase (obrigatório para workspace)
REACT_APP_SUPABASE_URL=https://xxx.supabase.co
REACT_APP_SUPABASE_ANON_KEY=eyJhbGc...
# OU use service role key para acesso completo
SUPABASE_SERVICE_ROLE_KEY=eyJhbGc...

# Google Calendar (opcional, mas recomendado)
GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=GOCSPX-...
GOOGLE_REFRESH_TOKEN=1//0...

# WhatsApp (opcional)
WHATSAPP_PHONE_NUMBER=+55...
WHATSAPP_API_KEY=...
```

### Tabelas Supabase Obrigatórias

Execute os scripts SQL em `ARCHITECTURE_NOTES.md` para criar:
- `workspace_pages`
- `workspace_boards`
- `workspace_databases`

### ⚙️ Para Configuração Dinâmica de Credenciais (Avançado)

**Implementar Vercel KV (Redis)**:
1. Instale: `npm install @vercel/kv`
2. Modifique `api/_utils/credentials.ts` para usar KV em vez de Map
3. Configure Vercel KV no dashboard Vercel

**OU** crie uma tabela `tenant_credentials` no Supabase (veja ARCHITECTURE_NOTES.md)

### Diferenças Replit vs Vercel

| Funcionalidade | Replit | Vercel |
|---------------|--------|--------|
| Config via UI | ✅ Funciona | ❌ Requer KV |
| Workspace | ✅ Opcional | ✅ Com Supabase |
| Credenciais | ✅ Arquivo + Memória | ❌ Apenas env vars* |
| Auto-scaling | ❌ Limitado | ✅ Ilimitado |
| CDN Global | ❌ Não | ✅ Sim |

*Sem implementação de KV/Supabase table

## 🐛 Troubleshooting

### Erro 500 nas API Routes
- Verifique se todas as variáveis de ambiente estão configuradas
- Verifique os logs no painel do Vercel

### Login não funciona
- Confirme que JWT_SECRET está configurado
- Verifique credenciais: admin@empresa.com / 123456

### Google Calendar não carrega
- Verifique GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET e GOOGLE_REFRESH_TOKEN
- Confirme que o refresh token está válido

## 🔄 Atualizações

Para atualizar o deploy:
1. Faça push para o repositório GitHub
2. Vercel fará deploy automático
3. Ou use `vercel --prod` via CLI

## 📞 Suporte

Conversão para Vercel Serverless com limitações documentadas.
Veja `ARCHITECTURE_NOTES.md` e `VERCEL_CONVERSION_STATUS.md` para detalhes técnicos completos.
