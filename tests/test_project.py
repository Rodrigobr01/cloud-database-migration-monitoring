import os
import pathlib
import subprocess
import tempfile
import unittest
from decimal import Decimal
from scripts.cost import estimate

ROOT=pathlib.Path(__file__).resolve().parents[1]

class Costs(unittest.TestCase):
    def test_month(self):
        self.assertEqual(estimate(730,'.018',20,'.115','.40','.10'),Decimal('15.940'))
    def test_zero(self):
        self.assertEqual(estimate(0,0,0,0,0,0),0)
    def test_negative(self):
        with self.assertRaises(ValueError): estimate(-1,1,1,1,1,1)
    def test_hours(self):
        with self.assertRaises(ValueError): estimate(731,1,1,1,1,1)

class Scripts(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.path=pathlib.Path(self.tmp.name)
        for name in ('source.cnf','target.cnf'):
            (self.path/name).touch()
        # Stand-ins test shell orchestration only; no claim of database execution.
        self.bin=self.path/'bin'; self.bin.mkdir()
        self.stub('mariadb',"""#!/bin/bash
case "$*" in
  *SCHEMA_NAME*) printf '%s' "${EXISTING:-}";;
  *'-e SELECT'*) if [[ "$1" == *target* && "${MISMATCH:-}" == 1 ]]; then echo wrong; else echo rows; fi;;
  *cafe_db*) cat >/dev/null; echo counts;;
  *) cat > "$IMPORTED"; exit "${IMPORT_RC:-0}";;
esac
""")
        self.stub('mariadb-dump',"""#!/bin/bash
[[ "${DUMP_FAIL:-}" != 1 ]] || exit 9
echo 'CREATE DATABASE cafe_db;'
""")
        self.env=dict(os.environ, PATH=f"{self.bin}:{os.environ['PATH']}", IMPORTED=str(self.path/'imported'))
    def tearDown(self): self.tmp.cleanup()
    def stub(self,name,body):
        p=self.bin/name; p.write_text(body); p.chmod(0o755)
    def run_script(self,name,*args,**extra):
        return subprocess.run(['bash',str(ROOT/'scripts'/name),str(self.path/'source.cnf'),str(self.path/'target.cnf'),*map(str,args)],env=dict(self.env,**extra),capture_output=True,text=True)
    def test_migration_success(self):
        r=self.run_script('migrate.sh',self.path/'backup')
        self.assertEqual(r.returncode,0,r.stderr)
        self.assertIn('CREATE DATABASE',(self.path/'imported').read_text())
        self.assertEqual(len(list((self.path/'backup').glob('*.sha256'))),1)
    def test_existing_schema_refusal(self):
        r=self.run_script('migrate.sh',self.path/'backup',EXISTING='cafe_db')
        self.assertEqual(r.returncode,3)
        self.assertFalse((self.path/'imported').exists())
    def test_dump_failure(self):
        r=self.run_script('migrate.sh',self.path/'backup',DUMP_FAIL='1')
        self.assertNotEqual(r.returncode,0)
        self.assertFalse((self.path/'imported').exists())
    def test_import_failure(self):
        r=self.run_script('migrate.sh',self.path/'backup',IMPORT_RC='7')
        self.assertEqual(r.returncode,7)
    def test_validation_pass(self):
        r=self.run_script('validate.sh')
        self.assertEqual(r.returncode,0,r.stderr)
    def test_validation_mismatch(self):
        r=self.run_script('validate.sh',MISMATCH='1')
        self.assertNotEqual(r.returncode,0)
    def test_bash_syntax(self):
        for p in (ROOT/'scripts').glob('*.sh'):
            subprocess.run(['bash','-n',str(p)],check=True)
if __name__=='__main__': unittest.main()
