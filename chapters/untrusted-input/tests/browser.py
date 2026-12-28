"""Clicks through the pages of the tests in Chromium and prints one line for each result.

usage: browser.py page        the four attempts and the counter-check with testpage.py
       browser.py tables      the tables of the chapter with sites.py
       browser.py default     a cookie without SameSite, at once and after 125 seconds
"""
import sys
import time

from selenium import webdriver
from selenium.webdriver.common.by import By

SHOP, BLOG, FOREIGN = "https://shop.office.example", "https://blog.office.example", "https://stranger.example"
PAGE = "http://10.10.30.10:3000"
RUN = "%3Cimg%20src=x%20onerror=%22document.title='fremd'%22%3E"

options = webdriver.ChromeOptions()
for option in ("--headless=new", "--no-sandbox", "--disable-gpu", "--ignore-certificate-errors",
               "--host-resolver-rules=MAP *.example 127.0.0.1"):
    options.add_argument(option)
browser = webdriver.Chrome(options=options, service=webdriver.ChromeService("/usr/bin/chromedriver"))


def text():
    return browser.find_element(By.TAG_NAME, "body").text


def click(tag, number=0):
    browser.find_elements(By.TAG_NAME, tag)[number].click()
    time.sleep(0.5)


def comment(code):
    browser.get(PAGE)
    browser.find_element(By.NAME, "text").send_keys(code)
    click("button", 1)
    return browser.title


def page():
    def answer():
        for words, result in (("Approved", "freigegeben"), ("Not logged in", "nicht angemeldet")):
            if words in text():
                return result
        return "abgelehnt"

    browser.get(PAGE + "/login")
    results = ["geändert" if comment("<script>document.title = 'Hello from a stranger'</script>") == "Hello from a stranger" else "nein"]
    title = comment("<script>document.title = 'Cookie: ' + document.cookie</script>")
    results.append("sichtbar" if "session=" in title else "leer" if title.startswith("Cookie:") else "nein")
    for tag in ("button", "a"):
        browser.get("http://10.10.10.30:8000/stranger.html")
        click(tag)
        results.append(answer())
    browser.get(PAGE)
    click("button")
    results.append("geht" if answer() == "freigegeben" else "geht nicht")
    print("|".join(results))


def cookie(site, value):
    browser.get(f"{site}/cookie?{value.replace(' ', '%20')}")


def tables():
    for number in range(8):
        browser.get(f"{SHOP}/stelle{number}#{RUN}")
        time.sleep(0.5)
        if number == 4:
            click("a")
        print(f"place {number + 1}:", "ja" if browser.title == "fremd" else "nein")
    for name, site, tag in (("foreign form", FOREIGN, "button"), ("foreign link", FOREIGN, "a"),
                            ("form on the sister", BLOG, "button"), ("own form", SHOP, "button")):
        results = []
        for value, check in (("Lax", ""), ("Strict", ""), ("None", "/pruefen")):
            cookie(SHOP, f"session=boss; Path=/; Secure; SameSite={value}")
            browser.get(f"{site}/ausloeser?{check}")
            click(tag)
            results.append(text())
        print(f"{name}:", " ".join(results))
    browser.delete_all_cookies()

    browser.get(f"{SHOP}/csp")
    print("csp stops the code:", "nein" if browser.title == "fremd" else "ja")
    for name, site, frame in (("frame without a rule, foreign", FOREIGN, ""), ("frame with none, foreign", FOREIGN, "csp"),
                              ("frame with self, foreign", FOREIGN, "self"), ("frame with self, own", SHOP, "self")):
        browser.get(f"{site}/rahmen?{frame}")
        browser.switch_to.frame(0)
        print(f"{name}:", "geladen" if "inhalt" in text() else "leer")
        browser.switch_to.default_content()

    cookie(SHOP, "session=echt; Path=/; Secure")
    cookie(BLOG, "session=fremd; Path=/konto; Secure; Domain=office.example")
    browser.get(f"{SHOP}/konto")
    print("cookie of the sister:", text())
    browser.delete_all_cookies()
    browser.get(f"{SHOP}/konto")
    browser.delete_all_cookies()
    cookie(BLOG, "__Host-session=fremd; Path=/; Secure; Domain=office.example")
    browser.get(f"{SHOP}/konto")
    print("with __Host-:", text())


def default():
    cookie(SHOP, "session=boss; Path=/; Secure")
    for wait in (0, 125):
        time.sleep(wait)
        browser.get(f"{FOREIGN}/ausloeser")
        click("button")
        print(f"after {wait} seconds:", text())


try:
    {"page": page, "tables": tables, "default": default}[sys.argv[1]]()
finally:
    browser.quit()
