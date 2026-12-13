# Cloud Database Migration & Monitoring
**v1.0.0 · Rodrigo Brizola · Portfolio Cloud Junior**

Projeto independente inspirado no laboratório AWS re/Start de migração de MariaDB em EC2 para Amazon RDS. Demonstra backup lógico, verificação de integridade, cutover, isolamento de rede, IaC e observabilidade. Dados sintéticos e credenciais fictícias; não reproduz o ambiente original.

![Arquitetura AWS proposta](docs/architecture.png)

## Executar gratuitamente (local)
Pré-requisitos: Docker com Compose v2, Git opcional. No Windows use Docker Desktop/WSL2 se compatível com seu hardware, ou ambiente Linux. Não requer conta AWS.
```bash
cp .env.example .env
docker compose run --rm runner
```
O Compose inicia dois bancos MariaDB 10.11 isolados, sem publicar portas ao host. O runner importa o backup em um destino vazio e compara agregados e registros; depois testa a recusa de uma segunda importação. Esperado: 3 produtos, 2 pedidos, 3 itens, 4 unidades e 2450 centavos. Esses valores são fixtures, não métricas medidas.
Para repetir do zero, `docker compose down -v` **apaga os dados dos containers locais**. Os arquivos em backups/ ficam no host; são sensíveis em cenários reais. Pode removê-los manualmente. Não envie dados reais ao GitHub.

## Testes offline (sem Docker / sem AWS)
```bash
python -m unittest discover -s tests -v
python scripts/cost.py
```
Os testes unitários simulam os comandos de banco para validar o fluxo Bash, incluindo falha no dump, falha na restauração, recusa de destino existente e divergência de dados. Não substituem o teste MariaDB real. O GitHub Actions tem job separado que roda a integração Compose e a validação Terraform, sem deploy AWS.

## AWS opcional
O Terraform reutiliza uma VPC e SG de origem existentes, cria duas sub-redes isoladas e um RDS Single-AZ (MariaDB 10.11, TLS obrigatório, storage criptografado, segredo gerenciado, backup de 7 dias) e um alarme CPU. Não cria EC2, NAT Gateway, IAM de aplicação nem altera o Parameter Store automaticamente. A mudança de endpoint acontece só após validar a migração.
- [Runbook AWS e rollback](docs/RUNBOOK.md)
- [Custos ilustrativos e fontes](docs/COSTS.md)
- [Evidências e limitações](docs/VALIDATION.md)
- [Publicação sugerida](docs/LINKEDIN.md)

## Segurança e limitações
O ambiente local é uma reprodução didática, não uma arquitetura de produção; comunicação entre containers não usa TLS. Em AWS, exija validação do certificado, acesso privado, IAM restrito e usuário de aplicação separado. Não há alta disponibilidade do banco em Single-AZ. O Terraform é independente do laboratório; alterações de versão, classe e políticas precisam ser verificadas antes de qualquer uso pago.
No laboratório original, registros fornecidos confirmaram a criação do RDS MariaDB 10.5.29 e status available; não comprovam migração completa, cutover ou monitoramento. Nenhum recurso AWS foi criado por este projeto.
