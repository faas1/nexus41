#!/bin/bash

# Script de verificação automática do setup Supabase + Workspace
# ExecutiveAI Pro - Diagnostic Tool

echo "🔍 Verificando configuração Supabase + Workspace..."
echo ""

# Cores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Contadores
SUCCESS=0
WARNINGS=0
ERRORS=0

# Função para verificar
check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✅ $2${NC}"
        ((SUCCESS++))
    else
        echo -e "${RED}❌ $2${NC}"
        ((ERRORS++))
        if [ ! -z "$3" ]; then
            echo -e "   ${YELLOW}💡 Solução: $3${NC}"
        fi
    fi
}

check_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    ((WARNINGS++))
    if [ ! -z "$2" ]; then
        echo -e "   ${YELLOW}💡 $2${NC}"
    fi
}

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1️⃣  VERIFICANDO SECRETS DO REPLIT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Verificar JWT_SECRET
if [ -z "$JWT_SECRET" ]; then
    check 1 "JWT_SECRET configurada" "Adicione JWT_SECRET nos Replit Secrets"
else
    check 0 "JWT_SECRET configurada"
fi

# Verificar REACT_APP_SUPABASE_URL
if [ -z "$REACT_APP_SUPABASE_URL" ]; then
    check 1 "REACT_APP_SUPABASE_URL configurada" "Adicione a URL do Supabase nos Secrets"
else
    check 0 "REACT_APP_SUPABASE_URL configurada"
    echo "   URL: $REACT_APP_SUPABASE_URL"
fi

# Verificar REACT_APP_SUPABASE_ANON_KEY
if [ -z "$REACT_APP_SUPABASE_ANON_KEY" ]; then
    check 1 "REACT_APP_SUPABASE_ANON_KEY configurada" "Adicione a chave anon do Supabase nos Secrets"
else
    check 0 "REACT_APP_SUPABASE_ANON_KEY configurada"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2️⃣  VERIFICANDO ARQUIVOS NECESSÁRIOS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Verificar create_workspace_tables.sql
if [ -f "create_workspace_tables.sql" ]; then
    check 0 "Arquivo create_workspace_tables.sql existe"
else
    check 1 "Arquivo create_workspace_tables.sql existe" "Arquivo SQL não encontrado!"
fi

# Verificar workspaceStorage.ts
if [ -f "src/lib/workspaceStorage.ts" ]; then
    check 0 "Arquivo workspaceStorage.ts existe"
else
    check 1 "Arquivo workspaceStorage.ts existe" "Código de storage não encontrado!"
fi

# Verificar node_modules
if [ -d "node_modules" ]; then
    check 0 "node_modules instalados"
else
    check 1 "node_modules instalados" "Execute: npm install"
fi

# Verificar supabase-js instalado
if [ -f "node_modules/@supabase/supabase-js/package.json" ]; then
    check 0 "@supabase/supabase-js instalado"
else
    check 1 "@supabase/supabase-js instalado" "Execute: npm install"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3️⃣  VERIFICANDO ESTRUTURA DO CÓDIGO"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Verificar se workspaceStorage usa supabase
if grep -q "from '@supabase/supabase-js'" src/lib/workspaceStorage.ts 2>/dev/null; then
    check 0 "workspaceStorage importa Supabase"
else
    check_warning "workspaceStorage não importa Supabase" "Pode estar usando versão antiga"
fi

# Verificar se tem workspace_pages
if grep -q "workspace_pages" src/lib/workspaceStorage.ts 2>/dev/null; then
    check 0 "Código referencia workspace_pages"
else
    check 1 "Código referencia workspace_pages" "Storage pode estar desatualizado"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4️⃣  TESTES DE CONEXÃO (se Supabase configurado)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ ! -z "$REACT_APP_SUPABASE_URL" ] && [ ! -z "$REACT_APP_SUPABASE_ANON_KEY" ]; then
    # Teste simples de ping
    if curl -s --head "$REACT_APP_SUPABASE_URL/rest/v1/" > /dev/null 2>&1; then
        check 0 "Supabase URL acessível"
    else
        check 1 "Supabase URL acessível" "Verifique se a URL está correta"
    fi
    
    check_warning "IMPORTANTE: Execute no Supabase SQL Editor:" "NOTIFY pgrst, 'reload schema';"
else
    check_warning "Supabase não configurado" "Adicione as secrets primeiro"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 RESUMO DA VERIFICAÇÃO"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ Sucessos: $SUCCESS${NC}"
echo -e "${YELLOW}⚠️  Avisos: $WARNINGS${NC}"
echo -e "${RED}❌ Erros: $ERRORS${NC}"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}🎉 Configuração OK! Pronto para usar o Workspace!${NC}"
    echo ""
    echo "📚 Próximos passos:"
    echo "1. Execute o arquivo create_workspace_tables.sql no Supabase"
    echo "2. Execute: NOTIFY pgrst, 'reload schema';"
    echo "3. Faça login na aplicação"
    echo "4. Teste criar uma página no Workspace"
    echo ""
    echo "📖 Guia completo: SUPABASE_WORKSPACE_SETUP_GUIDE.md"
else
    echo -e "${RED}⚠️  Há $ERRORS erro(s) de configuração.${NC}"
    echo ""
    echo "📚 Consulte o guia completo:"
    echo "   SUPABASE_WORKSPACE_SETUP_GUIDE.md"
    echo ""
    echo "🔧 Problemas comuns:"
    echo "   1. Secrets não configuradas → Adicione nos Replit Secrets"
    echo "   2. node_modules faltando → Execute: npm install"
    echo "   3. Tabelas não criadas → Execute create_workspace_tables.sql"
fi

echo ""
