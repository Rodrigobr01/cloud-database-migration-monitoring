"""Illustrative, editable cost scenarios; not live AWS pricing."""
import argparse
from decimal import Decimal
def estimate(hours, hourly, storage, storage_rate, secret, alarm):
    values = [Decimal(str(v)) for v in (hours,hourly,storage,storage_rate,secret,alarm)]
    if any(v < 0 or not v.is_finite() for v in values):
        raise ValueError("Costs must be finite and nonnegative")
    h,r,g,s,k,a = values
    if h > 730:
        raise ValueError("Use at most 730 hours in this planning scenario")
    return h*r+g*s+k+a
if __name__ == '__main__':
    p=argparse.ArgumentParser()
    for key,default in [('hours','730'),('hourly','0.018'),('storage','20'),('storage-rate','0.115'),('secret','0.40'),('alarm','0.10')]:
        p.add_argument('--'+key,default=default)
    a=p.parse_args()
    print(f"Illustrative USD/month: {estimate(a.hours,a.hourly,a.storage,a.storage_rate,a.secret,a.alarm):.2f}")
