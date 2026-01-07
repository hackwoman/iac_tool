.PHONY: init plan apply destroy validate fmt clean help

# 默认目标
help:
	@echo "Sealos IaC 项目管理命令"
	@echo ""
	@echo "可用命令:"
	@echo "  make init      - 初始化 Terraform"
	@echo "  make validate  - 验证 Terraform 配置"
	@echo "  make fmt       - 格式化 Terraform 代码"
	@echo "  make plan      - 预览变更"
	@echo "  make apply     - 应用配置"
	@echo "  make destroy   - 销毁资源"
	@echo "  make clean     - 清理临时文件"

init:
	cd terraform && terraform init

validate:
	cd terraform && terraform validate

fmt:
	cd terraform && terraform fmt -recursive

plan:
	cd terraform && terraform plan

apply:
	cd terraform && terraform apply

destroy:
	cd terraform && terraform destroy

clean:
	cd terraform && rm -rf .terraform .terraform.lock.hcl terraform.tfstate*


