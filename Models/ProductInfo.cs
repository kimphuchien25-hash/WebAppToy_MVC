using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace WebAppToy.Models
{
    public class ProductInfo
    {
        public int ProId { get; set; }
        public string ProName { get; set; }
        public string ProImage { get; set; }
        public double ProPrice { get; set; }
        public double ProOldPrice { get; set; }
        public string ProShortDescription { get; set; }
        public string ProLongDescription { get; set; }
        public int CatId { get; set; }
        public string ProCategory { get; set; }
    }
}