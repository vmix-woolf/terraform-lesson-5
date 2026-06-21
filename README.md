# ДЗ-5. Terraform Infrastructure on AWS

## 1. Опис проєкту

Цей проєкт містить Terraform-конфігурацію для створення базової інфраструктури в AWS. Інфраструктура описана у вигляді окремих модулів, що дозволяє повторно використовувати код, спрощує підтримку та робить структуру проєкту зрозумілою для команди.

У межах проєкту налаштовуються:

- S3 bucket для зберігання Terraform state;
- DynamoDB table для блокування state;
- VPC з публічними та приватними підмережами;
- Internet Gateway для публічного доступу;
- NAT Gateway для виходу приватних підмереж в інтернет;
- ECR repository для зберігання Docker images.

Регіон AWS для цього завдання:

```text
us-west-2
```

## 2. Структура проєкту

```text
.
├── main.tf
├── backend.tf
├── outputs.tf
├── README.md
└── modules/
    ├── s3-backend/
    │   ├── s3.tf
    │   ├── dynamodb.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── vpc/
    │   ├── vpc.tf
    │   ├── routes.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ecr/
        ├── ecr.tf
        ├── variables.tf
        └── outputs.tf
```

## 3. Модуль s3-backend

Модуль `s3-backend` створює ресурси для централізованого зберігання Terraform state.

Модуль створює:

- S3 bucket для state-файлів;
- versioning для S3 bucket;
- server-side encryption для захисту state;
- public access block для S3 bucket;
- DynamoDB table для блокування Terraform state.

DynamoDB використовується для state locking відповідно до вимог домашнього завдання.

## 4. Модуль vpc

Модуль `vpc` створює мережеву інфраструктуру AWS.

Модуль створює:

- VPC з CIDR block `10.0.0.0/16`;
- 3 public subnets;
- 3 private subnets;
- Internet Gateway;
- Elastic IP для NAT Gateway;
- NAT Gateway;
- public route table;
- private route table;
- route table associations для public і private subnets.

Public subnets мають маршрут до інтернету через Internet Gateway. Private subnets мають вихід в інтернет через NAT Gateway.

## 5. Модуль ecr

Модуль `ecr` створює Elastic Container Registry repository для зберігання Docker images.

Модуль налаштовує:

- ECR repository;
- image scanning on push;
- repository policy;
- output з URL репозиторію.

## 6. Порядок запуску Terraform

Перед запуском потрібно переконатися, що AWS CLI налаштований і користувач має доступ до потрібного AWS account.

Перевірка AWS identity:

```bash
aws sts get-caller-identity
```

Оскільки backend-ресурси створюються самим Terraform, перший запуск потрібно виконувати без підключення remote backend:

```bash
terraform init -backend=false
terraform plan
terraform apply
```

Після створення S3 bucket і DynamoDB table можна ініціалізувати backend та перенести state:

```bash
terraform init -migrate-state
```

Після цього стандартний робочий порядок такий:

```bash
terraform init
terraform plan
terraform apply
```

## 7. Видалення ресурсів

Після перевірки домашнього завдання ресурси потрібно видалити, щоб уникнути зайвих витрат в AWS.

Команда для видалення інфраструктури:

```bash
terraform destroy
```

Важливо: команда `terraform destroy` також видаляє S3 bucket і DynamoDB table, які використовуються для Terraform state. Тому після повного видалення інфраструктури remote backend також буде видалено.

Якщо потрібно знову розгорнути інфраструктуру після повного destroy, потрібно повторити початковий порядок:

```bash
terraform init -backend=false
terraform apply
terraform init -migrate-state
```

## 8. Outputs

Проєкт виводить основну інформацію про створені ресурси:

- S3 bucket name;
- S3 bucket URL;
- DynamoDB table name;
- VPC ID;
- public subnet IDs;
- private subnet IDs;
- Internet Gateway ID;
- NAT Gateway ID;
- ECR repository URL.