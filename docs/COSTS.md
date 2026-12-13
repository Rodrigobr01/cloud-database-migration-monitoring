# Estimativa de custos — USD
Execução local: sem cobrança AWS; usa recursos de hardware e energia já existentes. Docker Engine em Linux ou alternativa compatível; Docker Desktop sujeito aos termos de licença.
AWS opcional: cenário **ilustrativo**, não cotação atual; região de referência us-west-2, 730h, Single-AZ, 20 GiB gp3.
| Item | Hipótese | USD/mês |
|---|---:|---:|
| RDS compute | 730 × 0,018/h | 13,14 |
| Storage | 20 × 0,115/GiB | 2,30 |
| Secrets Manager | 1 × 0,40 | 0,40 |
| CloudWatch alarm | 1 × 0,10 | 0,10 |
| Total ilustrativo | | 15,94 |
Não inclui EC2 existente, transferência de dados, CPU credits, chamadas a segredos, backups adicionais, snapshots retidos, impostos ou conversão cambial. Não pressupõe Free Tier. Mesmo parado, storage e snapshots podem custar.
Ajuste as hipóteses: `python scripts/cost.py --hours 730 --hourly 0.018`.
Antes de aplicar, valide valores atuais no [AWS Pricing Calculator](https://calculator.aws/), [RDS MariaDB](https://aws.amazon.com/rds/mariadb/pricing/), [Secrets Manager](https://aws.amazon.com/secrets-manager/pricing/) e [CloudWatch](https://aws.amazon.com/cloudwatch/pricing/). Nenhum recurso AWS foi criado por este projeto.
