# Validação v1.0.0
| Verificação | Resultado |
|---|---|
| Python unittest | 11 testes offline aprovados |
| Bash `-n` | Aprovado para os três scripts (teste unitário) |
| Estimativa ilustrativa | USD 15,94 por mês com hipóteses padrão |
| Diagrama Graphviz | Renderizado em PNG |
| Integração MariaDB / Compose | Não executada localmente: Docker indisponível no executor |
| Terraform init, validate, plan | Não executados localmente: Terraform indisponível |
| Deploy AWS | Não realizado, sem autorização de custo |
| CloudWatch real | Não verificado neste projeto |
| CI remoto | Workflow definido, execução remota não confirmada |
Os testes offline usam clientes de banco simulados, e não comprovam funcionamento do MariaDB real. A integração CI prevista usa dois containers reais. Não copie logs do Vocareum: podem conter credenciais. Evidência anterior fornecida pelo usuário: RDS 10.5.29, db.t3.micro, status available; migração, cutover e monitoramento não confirmados.
