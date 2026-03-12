# Serverless File Processor (AWS + Terraform)

Projeto simples de **arquitetura serverless orientada a eventos** utilizando **AWS Lambda, Amazon S3 e Terraform**.

A aplicação dispara automaticamente uma função Lambda sempre que um arquivo é enviado para um bucket S3. A Lambda lê o conteúdo do arquivo e registra o conteúdo nos logs do CloudWatch.

---

## Arquitetura

Fluxo da aplicação:

```
Upload de arquivo no S3
        ↓
Evento ObjectCreated
        ↓
S3 invoca a Lambda
        ↓
Lambda lê o arquivo
        ↓
Conteúdo é registrado no CloudWatch Logs
```

---

## Tecnologias Utilizadas

* Terraform
* AWS Lambda
* Amazon S3
* AWS SDK for JavaScript v3
* Node.js 20

---

## Infraestrutura

Os seguintes recursos são provisionados via Terraform:

* Bucket S3 para upload de arquivos
* Função Lambda responsável por processar os arquivos
* IAM Role e Policy para permissões da Lambda
* Permissão para o S3 invocar a Lambda
* Notificação do bucket para disparar a função em uploads

---

## Estrutura do Projeto

```
.
├── terraform
│   └── main.tf
│
├── app
│   └── index.js
│
└── README.md
```

---

## Como executar

1. Inicializar o Terraform

```
terraform init
```

2. Validar a infraestrutura

```
terraform validate
```

3. Criar os recursos na AWS

```
terraform apply
```

---

## Teste

Faça upload de um arquivo no bucket dentro da pasta:

```
uploads/
```

Exemplo:

```
uploads/test.txt
```

Após o upload:

1. A Lambda será executada automaticamente
2. O conteúdo do arquivo será registrado nos logs do CloudWatch.

---

## Objetivo do Projeto

Este projeto foi desenvolvido para demonstrar:

* Arquitetura **event-driven**
* Uso de **serverless na AWS**
* Provisionamento de infraestrutura com **Infrastructure as Code**
* Integração entre **S3 e Lambda**
