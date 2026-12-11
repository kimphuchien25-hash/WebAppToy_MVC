using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Controllers
{
    public class ProductController : Controller
    {
        private GalacticToy_DbContext dbContext = new GalacticToy_DbContext(); //Khai báo 1 lần để sử dụng lại nhiều lần
        // GET: Product
        public ActionResult Index(int? id)
        {
            if(id==null)
            {
                Category category = dbContext.Categories.First();
                id = category.Id;
            }
            List<Product> products = dbContext.Products.Where(p => p.CatId == id).ToList();

            return View(products);
        }

        public ActionResult ProductTwo()
        {
            return View();
        }

        public ActionResult Details(int id)
        {
            Product product = dbContext.Products.Find(id);

            return View(product);
        }

        public ActionResult GetCategory()
        {
            var categories = dbContext.Categories;

            return PartialView("_Sidebar", categories);
        }
    }
}