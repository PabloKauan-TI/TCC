-- Criar base do sistema
CREATE DATABASE IF NOT EXISTS app;

-- Garantir autenticacao nativa e permissoes completas para a aplicacao
CREATE USER IF NOT EXISTS 'Pablo_K'@'%' IDENTIFIED WITH mysql_native_password BY 'P4bl01234.';
GRANT ALL PRIVILEGES ON *.* TO 'Pablo_K'@'%' WITH GRANT OPTION;

-- Garantir acesso ao root em qualquer host da rede interna
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH mysql_native_password BY 'root';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;

FLUSH PRIVILEGES;
