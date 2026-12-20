import sqlite3

db = r"C:\Users\yaowang\Documents\text py\work1\new-api-hcnsec-main\one-api.db"
con = sqlite3.connect(db)
cur = con.cursor()

cur.execute("DELETE FROM setups")
print("setups deleted:", cur.rowcount)

cur.execute("DELETE FROM users WHERE role = 100")
print("root users deleted:", cur.rowcount)

cur.execute("DELETE FROM options WHERE key IN ('SelfUseModeEnabled', 'DemoSiteEnabled')")
print("options cleaned:", cur.rowcount)

con.commit()
print("remaining root users:", cur.execute("SELECT COUNT(*) FROM users WHERE role=100").fetchone()[0])
print("remaining setups:", cur.execute("SELECT COUNT(*) FROM setups").fetchone()[0])
con.close()
