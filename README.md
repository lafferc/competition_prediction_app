# competition_prediction_app ![](https://img.shields.io/badge/python-3.8,3.9,3.10,3.11,3.12-blue.svg) ![](https://img.shields.io/badge/Django-3.2,4.2-blue.svg)

## Installation steps

`sudo -E make install SITE=sitename.com`


## Upgrade steps
`sudo -E make update SITE=sitename.com`


## Installing dev env
`export DJANGO_DEBUG=True`

`make dev`

### For fresh installs add a superuser and run Django server
`./manage.py createsuperuser`

`./manage.py runserver`
