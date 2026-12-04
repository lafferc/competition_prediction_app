SITE        ?= mysite                      # override: make install SITE=beta.mysite
target_dir  ?= /var/www/$(SITE)
media_dir   ?= /var/www/media/$(SITE)
venv        ?= $(target_dir)/venv
conf_name   := $(SITE).conf
PYTHON      ?= python3

# OS detection 
ifneq (,$(wildcard /etc/debian_version))
  webserver := apache2
  webuser   := www-data
  webdir    := /etc/apache2/sites-available
else
  webserver := httpd
  webuser   := apache
  webdir    := /etc/httpd/conf.d
endif

.PHONY: install update dev check_debug vhost

install:
	@echo "Installing $$(cat VERSION) as $(SITE)"
	mkdir -p $(target_dir) $(media_dir)
	$(PYTHON) -m venv $(venv)
	$(venv)/bin/pip install -r requirements.txt
	rsync -rv --exclude=".*" --exclude="config.db" ./ $(target_dir)/
	$(venv)/bin/python $(target_dir)/manage.py collectstatic
	$(venv)/bin/python $(target_dir)/manage.py migrate
	$(venv)/bin/python $(target_dir)/manage.py createsuperuser
	chown -R $(webuser):$(webuser) $(target_dir) $(media_dir)
	$(MAKE) vhost SITE=$(SITE)
	service $(webserver) reload

update:
	@echo "Upgrading $(SITE) to $$(cat VERSION)"
	service apache2 stop
	@echo "backing up config.db to backups/$(SITE)_config_backup_$$(date +%Y%m%d).db"
	mkdir -p backups/
	cp $(target_dir)/config.db backups/$(SITE)_config_backup_$$(date +%Y%m%d).db
	$(venv)/bin/pip install -r requirements.txt
	rsync -rv --exclude=".*" --exclude="config.db" ./ $(target_dir)/
	$(venv)/bin/python $(target_dir)/manage.py collectstatic --noinput
	$(venv)/bin/python $(target_dir)/manage.py migrate
	chown -R $(webuser):$(webuser) $(target_dir)
	service $(webserver) reload

vhost:
	sed -e 's|@SITE@|$(SITE)|g' \
	    -e 's|@TARGET_DIR@|$(target_dir)|g' \
	    -e 's|@MEDIA_DIR@|$(media_dir)|g' \
	    -e 's|@WEBUSER@|$(webuser)|g' \
	    vhost.conf.in > $(webdir)/$(conf_name)
	@if [ -x /usr/sbin/a2ensite ]; then a2ensite $(conf_name); fi


dev:
	@echo "Installing dev env"
	$(PYTHON) -m venv venv/
	venv/bin/pip install -r requirements_dev.txt
	$(MAKE) check_debug
	venv/bin/python ./manage.py migrate
	@echo source /venv/bin/activate


check_debug:
	@if [ -z "$$DJANGO_DEBUG" ]; then \
	    echo "Variable DJANGO_DEBUG is not set."; \
	    exit 1; \
	else \
	    echo "Variable DJANGO_DEBUG is set to: $$DJANGO_DEBUG"; \
	fi
