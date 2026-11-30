# MatchMarcha

Aplicação React/Vite com API PHP e banco MariaDB do XAMPP.

## Ambiente local neste computador

- Aplicação: http://localhost:5173
- API: http://localhost/MatchMarcha/api
- phpMyAdmin: http://localhost/phpmyadmin/
- Banco: `MatchMarcha`, importado de `MatchMarcha.sql` com os dados fictícios de demonstração.
- PHP/XAMPP: `/opt/lampp`; projeto servido diretamente desta pasta, sem cópia do código.

Para iniciar novamente:

```bash
sudo /opt/lampp/lampp start
systemctl --user start matchmarcha-web.service
```

Para parar somente o frontend:

```bash
systemctl --user stop matchmarcha-web.service
```

Para acompanhar seu log:

```bash
journalctl --user -u matchmarcha-web.service -f
```

O serviço do frontend não está habilitado para iniciar automaticamente no login. Como alternativa, pare o serviço e execute `cd web && npm run dev`. A porta é fixa (5173), pois é usada pelo CORS e pelo link de recuperação de senha.

## Configuração e dependências

As configurações privadas ficam em `.env` na raiz (Pusher, FIPE, SMTP e `DB_NAME`) e `web/.env` (somente chave pública e cluster do Pusher). Ambos são ignorados pelo Git. Reinicie o frontend depois de alterar seu `.env`.

```bash
/opt/lampp/bin/php .local/composer.phar install
cd web
npm ci
npm run build
```

O Composer foi instalado localmente em `.local/composer.phar`. Em outra máquina, pode ser usado um Composer já instalado. O banco deve ser importado **somente na instalação inicial**: a carga de demonstração não é idempotente. Não reimporte sobre o banco em uso.

No Linux, os nomes das tabelas precisam respeitar a capitalização de `MatchMarcha.sql`. O autoload também trata o nome `DataBase`, cujo arquivo é `Database.php`. O campo gênero é persistido como `M`/`F`, conforme o esquema.

O Apache expõe apenas `api` e `uploads`, por aliases em `/opt/lampp/etc/extra/httpd-matchmarcha.conf`, com acesso local. O usuário `daemon` tem permissões específicas para leitura das dependências e do `.env`, travessia da pasta pessoal e gravação em `uploads`. Arquivos PHP em uploads não são servidos. O backup da configuração anterior está em `/opt/lampp/apache2/conf/httpd.conf.before-matchmarcha`.

## Verificação realizada

Em 2026-11-30: build do frontend, sintaxe PHP, abertura da interface no Chromium, login e manutenção de sessão, consultas de perfil, veículos, solicitações, contatos e calendário. Cadastro com upload, edição e exclusão de um usuário temporário também verificados. O usuário temporário foi removido. Pusher autenticado e WebSocket conectado, FIPE com resposta HTTP 200 e SMTP autenticado sem envio de e-mail.

As 39 imagens de `~/Downloads/uploads.zip` foram extraídas para `uploads` em 2026-11-30 e verificadas via HTTP. A pasta permanece ignorada pelo Git. As integrações dependem das credenciais dos arquivos `.env`.
