DITA_TOOLS ?= ../dita-validation-tools
PROJECT_ROOT := $(CURDIR)
CONTENT_ROOT := src
DITA_MAP := src/5/5-0/ocp-5-0-navigation.ditamap
NETWORKING_MAP := src/5/5-0/networking/ocp-5-0-networking.ditamap

validate:
	$(DITA_TOOLS)/bin/dita-validate \
	  --project-root $(PROJECT_ROOT) \
	  --content-root $(CONTENT_ROOT) \
	  --map $(DITA_MAP)


validate-networking:
	$(DITA_TOOLS)/bin/dita-validate \
	  --project-root $(PROJECT_ROOT) \
	  --content-root $(CONTENT_ROOT) \
	  --map $(NETWORKING_MAP) \
	  --scope src/5/5-0/networking
