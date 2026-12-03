using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Apontamento.src.Screens
{
    public partial class frmFotoTelaCheia : Form
    {
        public frmFotoTelaCheia()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "FOTO");
        }

        public Image pImg = null;

        private void frmFotoTelaCheia_Shown(object sender, EventArgs e)
        {
            picFoto.Image = pImg;
        }
    }
}
