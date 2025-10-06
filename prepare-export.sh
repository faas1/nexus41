#!/bin/bash

echo "🧹 Preparando projeto para exportação..."
echo ""

echo "📦 Removendo node_modules (será reinstalado)..."
rm -rf node_modules

echo "🗑️  Removendo builds e caches..."
rm -rf dist .vite playwright-report test-results

echo "📄 Verificando arquivos do Vercel (não necessários no Replit)..."
if [ -f "vercel.json" ] || [ -d "api" ]; then
    echo "   ⚠️  Arquivos do Vercel detectados:"
    [ -f "vercel.json" ] && echo "      - vercel.json"
    [ -d "api" ] && echo "      - api/ (Serverless Functions)"
    [ -f "VERCEL_DEPLOY.md" ] && echo "      - VERCEL_DEPLOY.md"
    [ -f "VERCEL_CONVERSION_STATUS.md" ] && echo "      - VERCEL_CONVERSION_STATUS.md"
    echo "   💡 Esses arquivos são do Vercel e NÃO são necessários no Replit"
    echo "   💡 O Replit usa o diretório server/ ao invés de api/"
fi

echo "⚠️  IMPORTANTE: Backups do Git detectados!"
echo "   Os seguintes diretórios ocupam MUITO espaço:"
ls -d .git.backup* .git1 2>/dev/null | while read dir; do
    size=$(du -sh "$dir" 2>/dev/null | cut -f1)
    echo "   - $dir ($size)"
done
echo ""
echo "   ⚡ RECOMENDAÇÃO: Remova manualmente antes de exportar:"
echo "   rm -rf .git.backup* .git1"
echo ""

echo "📊 Tamanho atual do projeto:"
du -sh . 2>/dev/null

echo ""
echo "✅ Projeto preparado para exportação!"
echo ""
echo "📋 Próximos passos:"
echo "   1. (Opcional) Remova os backups do Git manualmente"
echo "   2. Baixe o projeto como ZIP"
echo "   3. Importe no Replit"
echo "   4. Execute: npm install"
echo "   5. Configure as secrets (JWT_SECRET, Supabase)"
echo "   6. Execute: node reload-workspace-schema.mjs"
echo "   7. Reinicie o workflow"
