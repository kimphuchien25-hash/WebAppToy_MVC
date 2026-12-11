using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Controllers
{
    public class HomeController : Controller
    {
        private GalacticToy_DbContext dbContext = new GalacticToy_DbContext();

        // GET: Home
        public ActionResult Index()
        {
            List<Product> products = dbContext.Products.OrderBy(p => p.ProId).ToList();
            return View(products);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                dbContext.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
