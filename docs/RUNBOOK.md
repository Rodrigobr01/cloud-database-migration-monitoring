# Runbook AWS (opcional, não executado)
1. Em conta de sandbox autorizada, confirme VPC, SG da EC2 de origem e CIDRs não utilizados em duas AZs. Não reutilize os identificadores do laboratório. Verifique permissões e custo. Use credenciais temporárias/role, não chaves estáticas.
2. Consulte versões e classe com `aws rds describe-orderable-db-instance-options --engine mariadb --db-instance-class db.t3.micro --region us-west-2`. Selecione uma versão 10.11 disponível. Copie terraform/example.tfvars.example para terraform/terraform.tfvars, preencha e mantenha a autorização falsa até aprovar custos.
3. Execute `terraform -chdir=terraform init` e `terraform -chdir=terraform validate`. Somente após aprovação explícita, ajuste allow_provisioning=true, execute `terraform -chdir=terraform plan -out=review.tfplan`, revise e aplique o plano. Não faça deploy no Vocareum se as políticas não permitirem.
4. Na EC2 de origem (MariaDB client e dump instalados), confirme conectividade privada ao endpoint. Obtenha as credenciais do destino via Secrets Manager usando IAM de menor privilégio. Baixe o CA bundle oficial da região da [documentação AWS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.SSL.html).
5. Crie dois option files com permissão 600, fora do repositório. Exemplo local de destino:
   ```ini
   [client]
   host=endpoint-rds
   port=3306
   user=dbadmin
   password=SUBSTITUIR_LOCALMENTE
   ssl-ca=/path/to/global-bundle.pem
   ssl-verify-server-cert
   ```
   O arquivo de origem aponta para MariaDB existente, com conta autorizada para ler e exportar cafe_db. Não registre senhas em shell, commits ou logs. Use cliente MariaDB compatível. Confirme TLS com `SHOW SESSION STATUS LIKE 'Ssl_cipher';` na conexão RDS.
6. Suspenda novas escritas durante a migração. Execute `bash scripts/migrate.sh /path/source.cnf /path/target.cnf`. O script é para destino vazio; recusa schema existente. Se houver importação parcial, investigue e use um destino limpo autorizado; não apague dados automaticamente.
7. Os scripts de validação inclusos são para o esquema sintético deste projeto. Em banco real da cafeteria, adapte as consultas às tabelas existentes: compare contagens, pedidos, itens, valores e amostras/chaves. Execute `bash scripts/validate.sh /path/source.cnf /path/target.cnf` apenas para o esquema de exemplo.
8. Configure um usuário de aplicação de privilégio mínimo e ajuste as credenciais via configuração segura. Guarde o endpoint original. Atualize manualmente `/cafe/dbUrl` no SSM Parameter Store; valide o histórico e um pedido novo. Se falhar antes de novas escritas, volte ao endpoint anterior. Depois de novas escritas, reconcilie os dados antes de rollback.
9. Na aba Monitoring do RDS, confira DatabaseConnections, CPUUtilization, FreeStorageSpace, FreeableMemory, IOPS. Abra uma sessão SQL, aguarde amostragem e feche. O alarme CPU do Terraform não envia notificações (sem SNS). Confirme estado e histórico.
10. Cleanup: confirme autorização de destruição e retenção. Desabilite deletion_protection usando mudança revisada, gere e revise plano destroy, então destrua. Snapshot final permanece e pode custar; remova apenas com aprovação. Não exclua VPC/EC2 preexistentes. Guarde estado e backups protegidos.
