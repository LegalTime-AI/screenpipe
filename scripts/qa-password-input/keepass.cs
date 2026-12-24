using System; using System.Drawing; using System.Windows.Forms;
class P { [STAThread] static void Main(){ var f=new Form{Text="Vault.kdbx - KeePass",Width=900,Height=600,TopMost=true}; 
 f.Controls.Add(new Label{Text="User Name: vaultuser77",Top=20,Left=20,Width=800}); f.Controls.Add(new Label{Text="Password: VaultPw55Zz shown",Top=60,Left=20,Width=800});
 f.Controls.Add(new TextBox{Top=120,Left=20,Width=800,Multiline=true,Height=200,Name="notes"}); f.Shown+=(s,e)=>{f.Activate(); f.Controls[2].Focus();}; Application.Run(f);} }
