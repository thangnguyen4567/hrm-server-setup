#!/bin/bash
# Script để reload config sau khi cập nhật file JSON trong Config

echo "=========================================="
echo "Reload Config cho HRM Core Services"
echo "=========================================="
echo ""

# Màu sắc
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Kiểm tra xem có thay đổi nào trong Config không
echo -e "${YELLOW}1. Kiểm tra mount volume:${NC}"
echo "Config directory: $(cd $(dirname $0)/.. && pwd)/BackEnd/Config"
echo ""

# Danh sách services cần restart
SERVICES=(
    "sharedapi"
    "hreapi"
    "evaapi"
    "sysapi"
    "notify"
    "identity"
    "health"
    "gateway"
    "processapi"
    "worker"
    "workergeneral"
    "workereva"
)

echo -e "${YELLOW}2. Các services sẽ được restart:${NC}"
for service in "${SERVICES[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${service}$"; then
        echo -e "  ${GREEN}✓${NC} $service"
    else
        echo -e "  ${RED}✗${NC} $service (not running)"
    fi
done
echo ""

# Hỏi xác nhận
read -p "Bạn có muốn restart tất cả services để reload config? (y/N): " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Hủy bỏ."
    exit 0
fi

echo ""
echo -e "${YELLOW}3. Đang restart services...${NC}"
echo ""

# Restart từng service
for service in "${SERVICES[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${service}$"; then
        echo "Restarting $service..."
        docker compose restart $service
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓${NC} $service restarted"
        else
            echo -e "${RED}✗${NC} Failed to restart $service"
        fi
        sleep 2  # Đợi một chút giữa các restarts
    fi
done

echo ""
echo -e "${GREEN}Hoàn thành!${NC}"
echo ""
echo "Lưu ý:"
echo "- Config files đã được mount từ host, thay đổi sẽ tự động phản ánh"
echo "- Sau khi restart, services sẽ đọc config mới"
echo "- Kiểm tra logs: docker compose logs -f <service_name>"

