#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
REPO_NAME="test-forward"
GITHUB_ORG="codecrypto-academy"
GITHUB_URL="https://github.com/${GITHUB_ORG}/${REPO_NAME}.git"

echo -e "${BLUE}🔧 Git Setup Script for codecrypto-academy${NC}"
echo ""

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${RED}❌ GitHub CLI (gh) is not installed${NC}"
    echo -e "${YELLOW}Install it with: brew install gh${NC}"
    exit 1
fi

# Check if gh is authenticated
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}🔑 GitHub CLI not authenticated. Running authentication...${NC}"
    gh auth login
fi

# Check if .git exists
if [ -d ".git" ]; then
    echo -e "${YELLOW}⚠️  Git repository already initialized${NC}"
else
    echo -e "${GREEN}📦 Initializing git repository...${NC}"
    git init
fi

# Create .gitignore if it doesn't exist
if [ ! -f ".gitignore" ]; then
    echo -e "${GREEN}📝 Creating .gitignore...${NC}"
    cat > .gitignore << 'EOF'
# Node modules
node_modules/
ts/node_modules/

# Build artifacts
sc/out/
sc/cache/
sc/broadcast/

# Environment files
.env
.env.local

# IDE files
.vscode/
.idea/
*.swp
*.swo
*~

# OS files
.DS_Store
Thumbs.db

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Temporary files
*.tmp
*.temp

# Contract addresses (generated)
ts/contract-addresses.json
EOF
else
    echo -e "${YELLOW}📝 .gitignore already exists, skipping...${NC}"
fi

# Add all files
echo -e "${GREEN}➕ Adding files to git...${NC}"
git add .

# Check if there are changes to commit
if git diff --staged --quiet; then
    echo -e "${YELLOW}⚠️  No changes to commit${NC}"
else
    echo -e "${GREEN}💾 Creating initial commit...${NC}"
    git commit -m "Initial commit: Meta-Transaction Testing with MinimalForwarder and Destino"
fi

# Check if main branch exists, if not create it
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null)
if [ -z "$CURRENT_BRANCH" ]; then
    echo -e "${GREEN}🌿 Creating main branch...${NC}"
    git branch -M main
elif [ "$CURRENT_BRANCH" != "main" ]; then
    echo -e "${GREEN}🌿 Renaming branch to main...${NC}"
    git branch -M main
fi

# Check if repository exists on GitHub
echo -e "${BLUE}🔍 Checking if repository exists on GitHub...${NC}"
if gh repo view "${GITHUB_ORG}/${REPO_NAME}" &> /dev/null; then
    echo -e "${GREEN}✅ Repository already exists on GitHub${NC}"
else
    echo -e "${YELLOW}📦 Repository doesn't exist. Creating it now...${NC}"
    
    # Create repository in the organization
    gh repo create "${GITHUB_ORG}/${REPO_NAME}" \
        --public \
        --description "Meta-Transaction Testing with MinimalForwarder and Destino - EIP712 and ERC2771Context implementation" \
        --confirm
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Repository created successfully!${NC}"
    else
        echo -e "${RED}❌ Failed to create repository${NC}"
        echo -e "${YELLOW}Make sure you have permission to create repositories in ${GITHUB_ORG}${NC}"
        exit 1
    fi
fi

# Check if remote already exists
if git remote | grep -q "origin"; then
    EXISTING_URL=$(git remote get-url origin)
    echo -e "${YELLOW}⚠️  Remote 'origin' already exists: ${EXISTING_URL}${NC}"
    if [ "$EXISTING_URL" != "$GITHUB_URL" ]; then
        echo -e "${BLUE}Updating remote URL to ${GITHUB_URL}${NC}"
        git remote set-url origin "$GITHUB_URL"
        echo -e "${GREEN}✅ Remote URL updated${NC}"
    fi
else
    echo -e "${GREEN}🔗 Adding remote origin...${NC}"
    git remote add origin "$GITHUB_URL"
fi

# Push to GitHub
echo ""
echo -e "${BLUE}📤 Pushing to GitHub...${NC}"
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}🎉 Successfully pushed to GitHub!${NC}"
    echo ""
    echo -e "${BLUE}🌐 View your repository at:${NC}"
    echo -e "   ${GREEN}https://github.com/${GITHUB_ORG}/${REPO_NAME}${NC}"
else
    echo ""
    echo -e "${RED}❌ Failed to push to GitHub${NC}"
    echo -e "${YELLOW}You can manually push with: git push -u origin main${NC}"
fi

# Show status
echo ""
echo -e "${BLUE}📊 Git Status:${NC}"
git status

echo ""
echo -e "${GREEN}✅ Git setup complete!${NC}"

