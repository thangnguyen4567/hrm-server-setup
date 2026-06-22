#!/bin/bash

# Script để sửa quyền truy cập cho các thư mục Shared trong Kubernetes
# Đảm bảo các container có thể đọc/ghi vào các thư mục được mount

SHARED_BASE="/home/vnr/HRM_Core/VNG_K8S/Shared"
SHARED_DIRS=("Config" "Resources" "SQL" "Logs")

# UID và GID của user vnr (được sử dụng trong securityContext của pods)
TARGET_UID=1000
TARGET_GID=1000

echo "=========================================="
echo "Updating permissions for Shared directories"
echo "=========================================="
echo ""

# Kiểm tra thư mục Shared có tồn tại không
if [ ! -d "$SHARED_BASE" ]; then
    echo "ERROR: Shared directory not found at $SHARED_BASE"
    exit 1
fi

# Sửa quyền cho từng thư mục
for dir in "${SHARED_DIRS[@]}"; do
    FULL_PATH="$SHARED_BASE/$dir"
    
    if [ -d "$FULL_PATH" ]; then
        echo "Processing: $FULL_PATH"
        
        # Set ownership
        sudo chown -R $TARGET_UID:$TARGET_GID "$FULL_PATH"
        
        # Set permissions: directories 755, files 644
        sudo find "$FULL_PATH" -type d -exec chmod 755 {} \;
        sudo find "$FULL_PATH" -type f -exec chmod 644 {} \;
        
        # Đảm bảo thư mục có quyền execute để có thể cd vào
        sudo chmod 755 "$FULL_PATH"
        
        echo "  ✓ Fixed permissions for $dir"
    else
        echo "  ⚠ Warning: Directory $FULL_PATH does not exist, creating..."
        sudo mkdir -p "$FULL_PATH"
        sudo chown -R $TARGET_UID:$TARGET_GID "$FULL_PATH"
        sudo chmod 755 "$FULL_PATH"
        echo "  ✓ Created and fixed permissions for $dir"
    fi
done

echo ""
echo "=========================================="
echo "Verifying permissions..."
echo "=========================================="

# Kiểm tra lại quyền
for dir in "${SHARED_DIRS[@]}"; do
    FULL_PATH="$SHARED_BASE/$dir"
    if [ -d "$FULL_PATH" ]; then
        OWNER=$(stat -c '%U:%G' "$FULL_PATH")
        PERMS=$(stat -c '%a' "$FULL_PATH")
        echo "$dir: Owner=$OWNER, Permissions=$PERMS"
    fi
done

echo ""
echo "=========================================="
echo "Done! Permissions have been updated."
echo "=========================================="
echo ""
echo "Note: After updating permissions, you may need to:"
echo "  1. Restart the pods: kubectl rollout restart deployment -n hrm"
echo "  2. Or delete and recreate PersistentVolumes if they are already bound"
echo ""

